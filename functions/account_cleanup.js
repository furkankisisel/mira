// Removes one person's data from the social rooms when their account is deleted.

async function deleteMatching(db, query) {
    const snapshot = await query.get();
    await Promise.all(snapshot.docs.map((doc) => db.recursiveDelete(doc.ref)));
}

async function removeFromRooms(db, uid) {
    const rooms = await db.collection('rooms').where('memberIds', 'array-contains', uid).get();
    for (const room of rooms.docs) {
        const ref = room.ref;
        const data = room.data();
        const others = (data.memberIds || []).filter((id) => id !== uid);

        // Nobody else is in the room: it goes with the account.
        if (data.ownerId === uid && others.length === 0) {
            await db.recursiveDelete(ref);
            continue;
        }

        await deleteMatching(db, ref.collection('posts').where('authorUid', '==', uid));
        await deleteMatching(db, ref.collection('nudges').where('fromUid', '==', uid));
        await deleteMatching(db, ref.collection('nudges').where('toUid', '==', uid));
        for (const habit of await ref.collection('habits').listDocuments()) {
            await habit.collection('progress').doc(uid).delete();
            await deleteMatching(db, habit.collection('progressHistory').where('uid', '==', uid));
        }
        await ref.collection('members').doc(uid).delete();

        const update = { memberIds: others };
        // The room stays for its other members, with one of them as owner.
        if (data.ownerId === uid) {
            const next = await ref.collection('members').doc(others[0]).get();
            update.ownerId = others[0];
            update.ownerName = (next.exists && next.data().displayName) || '';
        }
        await ref.update(update);
    }
}

module.exports = { removeFromRooms };
