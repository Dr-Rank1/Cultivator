# Data safety answer sheet

For Play Console > Policy and programs > App content > Data safety. Prepared 30 December 2026 for the release build `io.github.drrank1.ninefold`.
Reference: https://support.google.com/googleplay/android-developer/answer/10787469

## Answers
| Question | Answer |
| --- | --- |
| Does your app collect or share any of the required user data types? | **No** |
| Data types, purposes, sharing, encryption in transit, deletion requests | Not asked after "No" |

Google defines collection as transmitting data off the user's device. Data processed only on the device is out of scope. The store page will show "No data collected" and "No data shared with third parties".

## Why "No" is correct
| Area | Fact |
| --- | --- |
| Network | No `INTERNET` or `ACCESS_NETWORK_STATE` permission in the merged manifest (`docs/RELEASE_EVIDENCE.md`). `tests/test_release.gd` fails if one is enabled. |
| SDKs | Godot engine and Dialogue Manager only. No ads, analytics, crash reporting, billing, or sign-in. |
| Character name | Stored in the local save only. |
| Clipboard | Read only when the player taps Import save. Written only by Copy save and Copy diagnostics. |
| Backup | `android:allowBackup="false"`. |
| Feedback | Sent by the player outside the game, through email or a web form. |

## Other App content declarations
| Declaration | Answer |
| --- | --- |
| Privacy policy | Public URL of `PRIVACY_POLICY.md` |
| App access | All functionality is available without special access |
| Ads | No, my app does not contain ads |
| Advertising ID | No |
| Target audience | 13-15, 16-17, 18 and over. Leave under-13 groups unticked so the Families policy does not apply. |
| Appeal to children | No |
| News app | No |
| Government app | No |
| Financial features | My app doesn't provide any financial features |
| Health | My app does not have any health features |
| Content rating | See `docs/CONTENT_RATING.md` |

## Redo this sheet when
- any permission is added,
- ads, billing, analytics, crash reporting, cloud saves, or an in-game feedback form are added,
- a new addon or Android plugin ships.
