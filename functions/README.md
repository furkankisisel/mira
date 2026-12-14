# Firebase Cloud Function: deleteAccount

This function deletes the calling user's own Firebase Authentication account and removes their Firestore data.

## Endpoint
After deployment, you'll get a URL like:

```
https://<region>-<project-id>.cloudfunctions.net/deleteAccount
```

## Local development

- Install dependencies:

```
cd functions
npm install
```

- (Optional) Emulate functions:

```
firebase emulators:start --only functions
```

## Deploy

```
firebase deploy --only functions
```

## Security notes
- Callers must send their Firebase ID token as `Authorization: Bearer <token>`. Requests without a valid token get 401.
- Only the account that owns the token is deleted. The request body is ignored.
- Premium is granted with `give_premium.js`, not over HTTP.
