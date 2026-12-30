# Request Assist

Drafts a short outreach message that the requester can edit and copy.

## 1. What is sent, and to whom
Nothing leaves the phone. The drafter uses only blood type, units, hospital, urgency and area. It does not use names, phone numbers or coordinates.

## 2. On-device or cloud, and why
On-device and rule-based: it fills a template. It is not a trained language model. It needs no API key, works offline and costs nothing on the Spark plan. We give up varied, natural wording and Amharic drafting.

## 3. Cost per month for 500 users
On-device: USD 0. No model file and no new package; only a few Dart files are added (APK size change not measured).

Rejected cloud option (estimate): Gemini 3.5 Flash-Lite at USD 0.30 per 1M input tokens and USD 2.50 per 1M output tokens (checked 27 December 2026).
Assumptions: 500 users, 2 drafts each per month, 200 input and 100 output tokens per draft.
Input: 0.2M x 0.30 = USD 0.06. Output: 0.1M x 2.50 = USD 0.25. Total: about USD 0.31 per month, plus a server to keep the API key off the phone.

## 4. When it is slow, refuses or is wrong
- Slow (8 seconds): "The draft is taking too long. Nothing was changed."
- Refused: "The assistant would not write this draft. Nothing was changed."
- Wrong or injected text: "The draft did not match this request, so it was discarded."
- No consent: "You did not agree, so no draft was made."
- Other failure: "Drafting failed. Nothing was changed."

The user can try again or choose "Write my own".

## 5. Consent and disclosure wording
Before every draft a dialog asks: "Use the drafting assistant?" with "Blood type, units, hospital, urgency and area will be used to draft a message on this phone. Nothing is sent." The buttons are "Cancel" and "Continue". "Cancel" makes no draft.

A future version that sends data would say "... will be sent to <recipient>. Do not include names, phone numbers or medical history."

Line shown with every generated draft: "AI-generated suggestion - review before sharing".

## 6. What it never does without confirmation
It never posts a request, sends a message, changes a status or writes to Firestore. "Use text" only copies the edited message to the clipboard.
