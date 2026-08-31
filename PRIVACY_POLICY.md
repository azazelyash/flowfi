# Privacy Policy for Flowfi

**Last Updated:** August 31, 2026

Flowfi ("we", "our", or "the Application") is committed to protecting your privacy. This Privacy Policy explains how your information is handled when you use the Flowfi mobile application on Android.

---

## 1. Overview & Privacy Commitment

Flowfi is designed from the ground up as a **privacy-first, offline-first personal financial management tool**. We believe your spending habits, bank transactions, and personal budget numbers belong solely to you. Flowfi operates completely offline without requiring user registration, cloud synchronization, or external backend servers.

---

## 2. On-Device SMS Auto-Detection

When SMS permissions are explicitly granted by you, Flowfi scans incoming and inbox financial SMS messages strictly within your device's local memory to detect bank debit and credit notifications. 

- **100% Local Parsing:** All pattern matching, merchant identification, and draft generation occur exclusively on your physical device.
- **No Cloud Transmission:** Raw SMS text is never saved permanently, transmitted to external servers, shared with third parties, or uploaded to any cloud infrastructure.

---

## 3. Local Storage & Data Ownership

All transaction records, category limits, currency preferences, and profile data are stored in an encrypted local database (Hive) residing directly on your physical device. 

- **Full Data Ownership:** You maintain complete ownership of your data at all times.
- **Data Export & Portability:** You can export complete JSON snapshot backups of your data at any time directly through the app settings for personal archiving or device migration.
- **Data Erasure:** Uninstalling the Application permanently removes all locally stored data from your device.

---

## 4. Android Device Permissions Required & Purpose

Flowfi requests only the minimum set of permissions necessary to deliver core features:

| Permission | Purpose |
| :--- | :--- |
| `READ_SMS` / `RECEIVE_SMS` | Used exclusively to parse bank transaction alerts into pending expense drafts on-device. |
| `POST_NOTIFICATIONS` | Used to trigger local daily 9:00 PM expense logging reminders and SMS draft alerts. |
| `USE_BIOMETRIC` | Used for device-level biometric lock (Face ID / Fingerprint) to secure access to the app. |

---

## 5. Third-Party Analytics & Tracking

Flowfi contains **zero** third-party analytics trackers, advertising SDKs, profiling tools, or remote telemetry framework dependencies. We do **not**:
- Track device identifiers or advertising IDs (GAID).
- Collect location data or IP addresses.
- Monitor behavioral usage analytics.

---

## 6. Children's Privacy

Flowfi does not knowingly collect or solicit any personal data from anyone under the age of 13. Since all data remains locally on the user's device, no personal data is gathered or stored by us.

---

## 7. Policy Updates & Contact Information

This Privacy Policy is effective as of August 2026. Any future updates to this policy will be reflected in app updates and posted on this site.

If you have any questions or feedback regarding this Privacy Policy, please contact us at:
- **Email:** `yash@flowfi.app`
- **Developer/Application:** Flowfi Expense Tracker (`com.azazelyash.flowfi`)
