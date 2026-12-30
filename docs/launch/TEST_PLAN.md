# Test and rollout plan

Rules checked on 30 December 2026:
- https://support.google.com/googleplay/android-developer/answer/14151465
- https://support.google.com/googleplay/android-developer/answer/6346149

## The rule that sets the schedule
Personal developer accounts created after 13 November 2023 must run a closed test with **at least 12 testers opted in continuously for the last 14 days** before applying for production access. A tester who opts out and back in starts their 14 days again. Google may also ask for more testing if engagement was low. Review of the application usually takes seven days or less.

Recruit 20 testers so a few dropouts do not reset the clock.

## Dated checklist
Dates assume work starts Monday 11 January 2027. Shift every row by the same amount if the release bundle is later.

### Before testing
- [ ] Mon 11 Jan: Choose the title and package id. Create the app in Play Console.
- [ ] Mon 11 Jan: Publish the privacy policy and the feedback form.
- [ ] Mon 11 Jan - Fri 15 Jan: Invite 20 testers. Collect the Google account email each uses on Play.

### Internal testing (up to 100 testers, no setup required)
- [ ] Tue 12 Jan: Upload the signed AAB to Internal testing. Accept Play App Signing.
- [ ] Tue 12 Jan: Install from the Play link on two phones, one low-end. Play 15 minutes.
- [ ] Wed 13 Jan: Upload a second build and confirm the save survives the update.
- [ ] Thu 14 Jan: Read the pre-launch report and fix crashes.

### App setup (required before closed testing)
- [ ] Wed 13 - Thu 14 Jan: Privacy policy, app access (no login), ads (none), content rating, target audience, Data safety, category, store listing.

### Closed testing
- [ ] Fri 15 Jan: Create the closed track, add the tester email list, add the feedback link, submit for review.
- [ ] Mon 18 Jan (day 0): Confirm at least 12 testers have opted in. The 14 days count from the day the twelfth tester opted in.
- [ ] Mon 18 Jan: Send instructions: stay opted in for the full period, play a few sessions a week, reach Foundation Establishment, try one tribulation and one Secret Realm.
- [ ] Thu 21 Jan (day 3): Check opt-in count and Android vitals. Log feedback.
- [ ] Mon 25 Jan (day 7): Ship a fix build to the closed track. Tell testers what changed.
- [ ] Thu 28 Jan (day 10): Second feedback round.
- [ ] Fri 29 Jan (day 11): Ship the release candidate. Run the release checklist.

### Production access
- [ ] Tue 2 Feb (day 15): Confirm 12 or more testers with 14 continuous days. Apply from the Dashboard.
- [ ] Tue 2 Feb: Answer the three sections: about the closed test, about the game, about production readiness.
- [ ] By Tue 9 Feb: Expected decision. Keep the closed test running.

### Production
Google allows staged rollouts **only for updates, not for a first release**. The first launch therefore goes to a few countries, and the 10 / 50 / 100 percent steps apply from the first update onward.

- [ ] Wed 10 Feb: Release 1.0.0 to two or three English-speaking countries.
- [ ] Sat 13 Feb: Check vitals and reviews. Add more countries if healthy.
- [ ] Wed 17 Feb: Ship 1.0.1 as a staged rollout at 10%.
- [ ] Fri 19 Feb: Raise to 50% if the gates below hold.
- [ ] Mon 22 Feb: Raise to 100%.

## Gates for each rollout step
Hold each step at least 48 hours, then continue only if:
- user-perceived crash rate is under 0.5% and ANR rate under 0.25% (about half of Google's limits),
- no report of a lost or unloadable save,
- no new crash cluster in the top issues.

If a gate fails, use Manage rollout > Halt rollout, fix it, and ship a new build with a higher version code. Players who already updated stay on that build until the fix arrives.

## Feedback log
Keep one row per report. Google asks for a summary when you apply.

| Date | Tester | Device | Build | Area | Report | Action | Fixed in |
| --- | --- | --- | --- | --- | --- | --- | --- |
| | | | | | | | |

## Draft answers for the application
- Audience: adults who read xianxia or play idle RPGs and want a single-player game that works offline.
- What is unique: idle cultivation between hand-played duels and tribulations, with lives that end and carry insight forward.
- Readiness: automated tests, balance contracts, 30-minute stress runs on two screen sizes, and the fixes made during the closed test.
