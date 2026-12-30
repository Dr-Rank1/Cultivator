# After launch

## Android vitals
Source: https://developer.android.com/topic/performance/vitals (checked 30 December 2026). Crossing a limit can reduce visibility on Play.

| Metric | Google limit | Per phone model | Act at |
| --- | --- | --- | --- |
| User-perceived crash rate | 1.09% | 8% | 0.5% |
| User-perceived ANR rate | 0.47% | 8% | 0.25% |
| Excessive partial wake locks | 5% | none | 2% |
| Memory, games, 4 GB devices, foreground | 2.25 GB | none | 350 MB (our budget) |
| Bitmap memory, background | 200 MB | none | 100 MB |

Most metrics use a 28-day window. Memory uses the daily 90th percentile over 7 days, and Google says memory limits may affect visibility from 15 February 2027. Also watch slow cold starts and low-memory kills.

Turn on email alerts in Play Console. Check daily in launch week and for three days after each update, then weekly. The game has no analytics, so vitals and player reports are the only signals.

## Update cadence
| When | What |
| --- | --- |
| Within 48 hours | Hotfix for lost saves, crashes, or blocked progress |
| Weekly in the first month | Fixes and balance |
| Monthly after that | Fixes, balance, small content |
| Every quarter | A larger content update |
| Every year before 31 August | Raise the target SDK to Google's new requirement |

Every update goes through internal testing, then 10%, 50%, 100%.

## Feedback without an account
GitHub issues need an account, so they do not qualify. Use a form that accepts anonymous answers.

**Feedback link: `TODO: paste the public form URL here before the closed test.`**

1. Create a form in Tally (tally.so) or Google Forms. In Google Forms, turn off "Collect email addresses" and "Limit to 1 response".
2. Add these fields: what happened (required), what you expected, phone model, game version, diagnostics (optional, from Settings > Copy diagnostics), email for a reply (optional).
3. Open the link in a private browser window and send a test answer.
4. Put the link in the closed track's feedback field and in `CHANGELOG.md`.
5. Play also requires a public support email. Use a dedicated address.

Reply to reports within three days.

## Changelog
[CHANGELOG.md](CHANGELOG.md) is the public record. Publish it on the same page as the privacy policy and copy the short version into Play's release notes (500 characters max).
