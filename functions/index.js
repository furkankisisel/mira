/*
  Cloud Function: deleteAccount
  - Requires a Firebase ID token: "Authorization: Bearer <token>"
  - Deletes the caller's own account only; the request body is ignored
  - Deletes user from Auth
  - Deletes all Firestore documents for that user under conventional collections
  - Handles CORS and returns structured JSON
*/

const functions = require('firebase-functions');
const admin = require('firebase-admin');
const cors = require('cors')({ origin: true });

// Initialize admin once
try {
    admin.initializeApp();
} catch (e) {
    // no-op if already initialized
}

const db = admin.firestore();

// Helper to delete a collection in batches
async function deleteCollection(collectionRef, batchSize = 200) {
    let query = collectionRef.limit(batchSize);
    while (true) {
        const snapshot = await query.get();
        if (snapshot.empty) break;
        const batch = db.batch();
        snapshot.docs.forEach((doc) => batch.delete(doc.ref));
        await batch.commit();
    }
}

// Helper to delete a document and its subcollections (depth-1)
async function deleteDocumentRecursive(docRef) {
    const subcollections = await docRef.listCollections();
    for (const sub of subcollections) {
        await deleteCollection(sub);
    }
    await docRef.delete();
}

// Returns the caller's uid from the request's Firebase ID token, or null when
// the token is missing, invalid, expired or belongs to a deleted/disabled user.
async function getCallerUid(req) {
    const match = /^Bearer (\S+)$/i.exec(req.get('Authorization') || '');
    if (!match) return null;
    try {
        const decoded = await admin.auth().verifyIdToken(match[1], true);
        return decoded.uid;
    } catch (err) {
        console.warn('ID token rejected:', err.code);
        return null;
    }
}

exports.deleteAccount = functions.https.onRequest((req, res) => {
    cors(req, res, async () => {
        if (req.method !== 'POST') {
            return res.status(405).json({ error: 'Method Not Allowed' });
        }

        try {
            const uid = await getCallerUid(req);
            if (!uid) {
                return res.status(401).json({ error: 'Unauthorized' });
            }

            // Firestore cleanup (adjust to your app schema)
            // Example structure:
            // users/{uid} + subcollections; habits/{uid}_*, visions/{uid}_*, transactions owned by uid, etc.
            // Below we clean a typical structure: users doc + all subcollections
            const userDocRef = db.collection('users').doc(uid);
            await deleteDocumentRecursive(userDocRef);

            // If you store per-user docs in other top-level collections, delete them here as well.
            // Example: await deleteCollection(db.collection('habits').where('uid', '==', uid));
            // Example: await deleteCollection(db.collection('visions').where('uid', '==', uid));
            // Example: await deleteCollection(db.collection('transactions').where('uid', '==', uid));

            // Delete from Auth last
            await admin.auth().deleteUser(uid);

            return res.status(200).json({ ok: true });
        } catch (err) {
            console.error('deleteAccount error:', err);
            return res.status(500).json({ error: 'Internal error' });
        }
    });
});

/*
  Cloud Function: sendBugReport
  - Accepts JSON { email: string, message: string, deviceInfo?: string }
  - Stores bug report in Firestore
  - Returns success response
*/
exports.sendBugReport = functions.https.onRequest((req, res) => {
    cors(req, res, async () => {
        if (req.method !== 'POST') {
            return res.status(405).json({ error: 'Method Not Allowed' });
        }

        try {
            const { email, message, deviceInfo } = req.body || {};

            if (!email || typeof email !== 'string') {
                return res.status(400).json({ error: 'Missing or invalid email' });
            }

            if (!message || typeof message !== 'string' || message.trim().length === 0) {
                return res.status(400).json({ error: 'Missing or invalid message' });
            }

            // Store bug report in Firestore
            const bugReportRef = await db.collection('bug_reports').add({
                email: email.trim(),
                message: message.trim(),
                deviceInfo: deviceInfo || 'Not provided',
                timestamp: admin.firestore.FieldValue.serverTimestamp(),
                status: 'new'
            });

            return res.status(200).json({
                ok: true,
                reportId: bugReportRef.id,
                message: 'Bug report submitted successfully'
            });
        } catch (err) {
            console.error('sendBugReport error:', err);
            return res.status(500).json({ error: 'Internal error' });
        }
    });
});

/**
 * Helper: should this user get Turkish texts? The app stores its language code in
 * users/{uid}.language. Users without one (older app versions) keep Turkish.
 */
function prefersTurkish(userData) {
    const language = userData.language;
    return typeof language !== 'string' || language === '' || language === 'tr';
}

/**
 * Helper: send high-priority push notification to a list of user IDs via FCM multicast.
 * Excludes the author so they never receive notifications for their own actions.
 * buildText(isTr) returns { title, body } in the recipient's language.
 */
async function sendNotificationToUsers({ uids, excludeUid, buildText, data }) {
    const targetUids = (uids || []).filter((uid) => uid && uid !== excludeUid);
    if (targetUids.length === 0) return;

    // Fetch user documents to collect FCM device tokens
    const userDocs = await Promise.all(
        targetUids.map((uid) => db.collection('users').doc(uid).get())
    );

    // token -> { uid, isTr, channel, sound }; the map also removes duplicate tokens
    const recipients = new Map();

    userDocs.forEach((doc, idx) => {
        if (doc.exists) {
            const userData = doc.data();
            const userTokens = userData.fcmTokens || [];
            const isTr = prefersTurkish(userData);
            userTokens.forEach((t) => {
                if (typeof t === 'string' && t.trim().length > 0) {
                    recipients.set(t, Object.assign({ uid: targetUids[idx], isTr: isTr }, pushSoundOf(userData, t)));
                }
            });
        }
    });

    // A multicast message has one text and one sound, so send one per combination
    const groups = new Map();
    for (const [token, { isTr, channel, sound }] of recipients) {
        const key = JSON.stringify([isTr, channel, sound]);
        if (!groups.has(key)) groups.set(key, { isTr, channel, sound, tokens: [] });
        groups.get(key).tokens.push(token);
    }
    for (const { isTr, channel, sound, tokens } of groups.values()) {
        const { title, body } = buildText(isTr);
        await sendMulticast({
            tokens: tokens,
            channel: channel,
            sound: sound,
            title: title,
            body: body,
            data: data,
            uidOfToken: (t) => recipients.get(t).uid,
        });
    }
}

/**
 * Helper: the channel and sound chosen on the phone with this token. Phones
 * with an app from before notification sounds still have the old channel.
 */
function pushSoundOf(userData, token) {
    const saved = (userData.pushSounds || {})[token] || {};
    return {
        channel: typeof saved.channel === 'string' && saved.channel ? saved.channel : 'social_interactions_v2',
        sound: typeof saved.sound === 'string' ? saved.sound : 'default',
    };
}

/** Helper: send one text to the given tokens and remove the tokens FCM rejects. */
async function sendMulticast({ tokens, channel, sound, title, body, data, uidOfToken }) {
    // FCM Multicast payload with branded Mira styling & notification channels
    const message = {
        tokens: tokens,
        notification: {
            title: title,
            body: body,
        },
        data: Object.assign({}, data || {}, {
            title: title,
            body: body,
            click_action: 'FLUTTER_NOTIFICATION_CLICK',
        }),
        android: {
            priority: 'high',
            notification: {
                channelId: channel,
                icon: 'ic_stat_mira',
                color: '#2E7D32',
                defaultSound: true,
                defaultVibrateTimings: true,
            },
        },
        apns: {
            payload: {
                aps: Object.assign({ badge: 1 }, sound ? { sound: sound } : {}),
            },
        },
    };

    try {
        const response = await admin.messaging().sendEachForMulticast(message);
        console.log(`Multicast sent: ${response.successCount} success, ${response.failureCount} failed`);

        // Clean up unregistered or invalid tokens if any
        if (response.failureCount > 0) {
            const badTokens = [];
            response.responses.forEach((resp, idx) => {
                if (!resp.success) {
                    const errCode = resp.error ? resp.error.code : '';
                    if (
                        errCode === 'messaging/invalid-registration-token' ||
                        errCode === 'messaging/registration-token-not-registered'
                    ) {
                        badTokens.push(tokens[idx]);
                    }
                }
            });

            for (const t of badTokens) {
                const targetUid = uidOfToken(t);
                if (targetUid) {
                    await db.collection('users').doc(targetUid).update(
                        'fcmTokens', admin.firestore.FieldValue.arrayRemove(t),
                        new admin.firestore.FieldPath('pushSounds', t), admin.firestore.FieldValue.delete()
                    ).catch(() => {});
                }
            }
        }
    } catch (err) {
        console.error('Error sending FCM multicast notification:', err);
    }
}

/**
 * Trigger: When a member writes a note in a social room.
 * Sends push notifications to all other room members even if app is closed/terminated.
 */
exports.onRoomPostCreated = functions.firestore
    .document('rooms/{roomId}/posts/{postId}')
    .onCreate(async (snap, context) => {
        try {
            const post = snap.data();
            const { roomId, postId } = context.params;
            if (!post) return null;

            const authorUid = post.authorUid;
            const content = post.content || '';

            const roomSnap = await db.collection('rooms').doc(roomId).get();
            if (!roomSnap.exists) return null;
            const roomData = roomSnap.data();
            const memberIds = roomData.memberIds || [];

            const body = content.length > 120 ? content.substring(0, 117) + '...' : content;

            await sendNotificationToUsers({
                uids: memberIds,
                excludeUid: authorUid,
                buildText: (isTr) => {
                    const authorName = post.authorName || (isTr ? 'Bir üye' : 'A member');
                    const roomName = roomData.name || (isTr ? 'Sosyal Oda' : 'Social Room');
                    return { title: `📝 ${authorName} • ${roomName}`, body: body };
                },
                data: {
                    type: 'room_post',
                    roomId: roomId,
                    postId: postId,
                },
            });
            return null;
        } catch (err) {
            console.error('Error in onRoomPostCreated:', err);
            return null;
        }
    });

/**
 * Trigger: When a member sends a nudge (dürtme) to another member.
 * Sends push notification to the targeted user even if app is closed/terminated.
 */
exports.onRoomNudgeCreated = functions.firestore
    .document('rooms/{roomId}/nudges/{nudgeId}')
    .onCreate(async (snap, context) => {
        try {
            const nudge = snap.data();
            const { roomId, nudgeId } = context.params;
            if (!nudge) return null;

            const fromUid = nudge.fromUid;
            const toUid = nudge.toUid;

            if (!toUid || toUid === fromUid) return null;

            const roomSnap = await db.collection('rooms').doc(roomId).get();
            const roomData = roomSnap.exists ? roomSnap.data() : {};

            await sendNotificationToUsers({
                uids: [toUid],
                excludeUid: fromUid,
                buildText: (isTr) => {
                    const fromName = nudge.fromName || (isTr ? 'Bir üye' : 'A member');
                    const roomName = roomData.name || (isTr ? 'Sosyal Oda' : 'Social Room');
                    const message = nudge.message || (isTr ? 'Seni dürttü!' : 'Nudged you!');
                    return {
                        title: isTr ? `👊 ${fromName} seni dürtüyor!` : `👊 ${fromName} is nudging you!`,
                        body: `${roomName}: ${message}`,
                    };
                },
                data: {
                    type: 'room_nudge',
                    roomId: roomId,
                    nudgeId: nudgeId,
                },
            });
            return null;
        } catch (err) {
            console.error('Error in onRoomNudgeCreated:', err);
            return null;
        }
    });

/**
 * Trigger: When a member completes or progresses on a room habit.
 * Sends push notifications to other members to boost competition.
 */
exports.onRoomHabitProgressWritten = functions.firestore
    .document('rooms/{roomId}/habits/{habitId}/progress/{uid}')
    .onWrite(async (change, context) => {
        try {
            const before = change.before.exists ? change.before.data() : null;
            const after = change.after.exists ? change.after.data() : null;
            if (!after) return null;

            const { roomId, habitId, uid } = context.params;

            const wasCompleted = before ? (before.isCompleted === true) : false;
            const isNowCompleted = after.isCompleted === true;
            const prevVal = before ? (before.value || 0) : 0;
            const nowVal = after.value || 0;

            const isCompletedEvent = !wasCompleted && isNowCompleted;
            const isProgressEvent = !isNowCompleted && nowVal > prevVal;

            if (!isCompletedEvent && !isProgressEvent) {
                return null;
            }

            const [roomSnap, habitSnap] = await Promise.all([
                db.collection('rooms').doc(roomId).get(),
                db.collection('rooms').doc(roomId).collection('habits').doc(habitId).get(),
            ]);

            if (!roomSnap.exists) return null;
            const roomData = roomSnap.data();
            const memberIds = roomData.memberIds || [];

            const habitData = habitSnap.exists ? habitSnap.data() : null;
            const habitUnit = (habitData && habitData.unit) ? ` ${habitData.unit}` : '';
            const habitTarget = habitData ? (habitData.targetCount || 1) : 1;

            const diff = nowVal - prevVal;

            const buildText = (isTr) => {
                const memberName = after.displayName || (isTr ? 'Bir üye' : 'A member');
                const roomName = roomData.name || (isTr ? 'Sosyal Oda' : 'Social Room');
                const habitTitle = (habitData && habitData.title) || (isTr ? 'Alışkanlık' : 'Habit');

                if (isCompletedEvent) {
                    return isTr ? {
                        title: `🏆 ${memberName} hedefini tamamladı!`,
                        body: `${roomName} odasında "${habitTitle}" görevini bitirdi! Sıralamayı kaptırma, sen de yap! 🔥`,
                    } : {
                        title: `🏆 ${memberName} reached the goal!`,
                        body: `Finished "${habitTitle}" in ${roomName}! Keep your place in the ranking, do yours too! 🔥`,
                    };
                }
                return isTr ? {
                    title: `⚡ ${memberName} hız kesmiyor!`,
                    body: `${roomName} odasında "${habitTitle}" için +${diff}${habitUnit} ilerledi (${nowVal}/${habitTarget}). Rekabete katıl! 🚀`,
                } : {
                    title: `⚡ ${memberName} is not slowing down!`,
                    body: `+${diff}${habitUnit} on "${habitTitle}" in ${roomName} (${nowVal}/${habitTarget}). Join the race! 🚀`,
                };
            };

            await sendNotificationToUsers({
                uids: memberIds,
                excludeUid: uid,
                buildText: buildText,
                data: {
                    type: 'room_progress',
                    roomId: roomId,
                    habitId: habitId,
                    memberUid: uid,
                },
            });
            return null;
        } catch (err) {
            console.error('Error in onRoomHabitProgressWritten:', err);
            return null;
        }
    });

