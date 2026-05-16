# AGENTS.md

## Project Goal

This is a Flutter app with an AI chatbot feature. The chatbot currently contains dummy/static data. The goal is to remove all dummy data, improve the chatbot UI/UX, and integrate the real backend AI chat API.

The backend API routes are:

```js
router.use(isAuthenticated);

router.post("/chat", sendAiMessage);
router.get("/chat/:chatId", getAiChat);
router.get("/chat", listAiChats);