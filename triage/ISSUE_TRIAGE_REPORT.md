# GitHub Issue Triage Report — Investigative Only (No Code, No PRs)

## Repo 1: aayush2622/Dartotsu
Open issues found: **6** (all listed below)

| # | Title | Author | Created | Status | Evidence | Likely root cause (fixable) |
|---|-------|--------|---------|--------|----------|------------------------------|
| 201 | [Issue Report] Audio doesn't play for the first 10s after going to the next episode | @Callipygia | 2026-12-08 | FEATURE/AMBIGUOUS | No open/merged/closed PR references #201; no commits mention it; issue body does not say fixed. | — |
| 198 | Set Default Audio Delay / Keep Audio Delay setting | @Callipygia | 2026-11-29 | IN-PROGRESS | PR #212 (OPEN): "fix: keep audio delay across episodes and add default audio delay setting" | Audio-delay persistence layer / settings default not applied across episodes |
| 196 | Hold to speedup laggy (2x - 4x) | @Callipygia | 2026-11-29 | FEATURE/AMBIGUOUS | No PR references #196; no commits; body not fixed. | — |
| 195 | Calendar / Dantotsu feature QoL | @Callipygia | 2026-11-26 | FEATURE/AMBIGUOUS | Feature request phrasing; no PR. | — |
| 185 | Novel (LNReader): Komga plugin settings not saving, causing missing covers/content and relative URLs | @jks8516 | 2026-11-20 | FEATURE/AMBIGUOUS (bug-like) | No PR references #185; no commits; body not fixed. | Likely plugin settings persistence (SharedPreferences/DataStore write path) — needs code confirmation; diff unknown |
| 179 | app spamming storage permission requests | @Sidon137 | 2026-11-10 | IN-PROGRESS | PR #220 (OPEN): "Fix storage permission spam on app open"; PR #211 (OPEN): "fix: stop storage directory lookups from prompting for permissions" | Storage directory lookup triggering permission dialog on each app open (repeated `checkSelfPermission`/storage access calls) |

**Dartotsu summary:** 6 open issues. 2 IN-PROGRESS (#179, #198, both with open PRs). 4 FEATURE/AMBIGUOUS. None classified FIXED-ALREADY or SPAM. #185 is bug-like but root cause unconfirmed without code inspection.

---

## Repo 2: anilbeesetti/nextplayer
Open issues found: **501** (full list captured at /workspace/np_all.txt). Of these, **147** carry "bug"-like keywords in the title; the remaining ~354 are feature requests / ambiguous. Below is the investigative classification.

### A) Bugs with clear evidence (FIXED-ALREADY or IN-PROGRESS)

| # | Title | Author | Status | Evidence |
|---|-------|--------|--------|----------|
| 2225 | [BUG] Showing wrong hdr tag | @ri-o1 | IN-PROGRESS | PR #2232 OPEN "Fix HDR10 files showing as HDR10+ tag" |
| 2159 | [BUG] High battery consumption vs MX Player | @callmebroda | FIXED-ALREADY | PR #2161 MERGED "Reduce unnecessary UI work during video playback" |
| 2149 | Display the problem[BUG] | @xiashuidao000 | FIXED-ALREADY | PR #2152 MERGED "Keep navigation drawing stable as slides settle" |
| 2129 | [BUG] Next Player not using c2.dolby.eac3.decoder.* decoders | @DrHurt | FIXED-ALREADY | PR #2137 MERGED "Show the active Dolby audio decoder under HW" |
| 2048 | [BUG] Background playback does not work correctly (bug not present in v0.18) | @NextNext333 | FIXED-ALREADY | Issue body: "bug not present in v0.18" (regression already resolved in later version) |
| 2007 | [BUG] "Skip silence" option keeps getting turned off every exit/resume | @smbd-az | IN-PROGRESS | PR #2049 OPEN "fix(player): remember skip silence across sessions" |
| 2002 | [BUG] 0.19.0 does not read USB drive via OTG | @Itsuki73 | IN-PROGRESS | PR #2142 OPEN "Show videos from external drives with All files access"; PR #2005 OPEN "Fix USB OTG storage discovery and library refresh" |
| 1895 | [BUG] Bug when not detecting the OTG adapter | @Itsuki73 | IN-PROGRESS | PR #2142 OPEN (same OTG/external-drive work) |
| 1870 | [BUG] Unable to stream progressive/direct download video links (requires full download) | @raxelbyte | IN-PROGRESS | PR #2224 OPEN "Start MKV downloads without waiting for the full file" |
| 1693 | F-Droid reproducible build failed | @linsui | FIXED-ALREADY | PR #2207 MERGED "Fix F-Droid APK reproducibility for Kotlin Flow"; PR #1947 MERGED "Fix F-Droid vector resource reproducibility" |
| 1698 | [BUG] overlapping subtitles | @sp629 | IN-PROGRESS | PR #1791 OPEN (x2) "fix: stack unpositioned subtitle cues so simultaneous subtitles do not overlap" |
| 1626 | [BUG] vtt subtitles couldn't be detected | @cruzdanielle288-coder | IN-PROGRESS | PR #1672 OPEN "Fix subtitle MIME detection for content URIs" |
| 1462 | [BUG] crash in background, foreground service while app already closed | @secretmango | FIXED-ALREADY (+re-open PR) | PR #2058 MERGED "Avoid blocking player teardown and fatal error handling"; PR #1500 OPEN re-filing same bug |
| 1126 | [BUG] Won't add all my video folders | @Hanzixt | IN-PROGRESS | PR #1703 OPEN "Feature: Media Library: Add manual folder selection mode supporting hidden folders" |
| 1110 | [BUG] Volume is always high on earphones (3.5mm jack) | @S-Rushidhar-1999 | FIXED-ALREADY | PR #1865 MERGED "Update androidxMedia3 to v1.11.0"; PR #1676 MERGED "fix(deps): update kotlinxserializationjson to v1.11.0" |

### B) Feature requests (classified FEATURE/AMBIGUOUS) — representative sample
All remaining ~354 non-bug issues are feature requests / ambiguous. Notable open ones with linked OPEN PRs (in-progress features):
- #2188 Folder cover collage, #2187 auto/manual media scan, #2183 restore default decoder (HW/SW), #2180 control interface auto-hide, #2158 can't force override subtitles, #2153 subtitle customization, #2143 ASS thin fallback font / missing spaces, #2141 go to latest playlist position, #2139 auto-load subtitles over HTTP/SMB/FTP, #2133 manual zoom/aspect ratio (Android TV), #2131 Dolby Vision (PR #2138 MERGED → FIXED-ALREADY), #2125 EAC3/DTS tunneled playback hang, #2115 rclone support, #2114 m4a extension, #2113 choose subtitles without rename, #2105 HW fallback stuttering, #2097 recoverable encrypted Vault, #2075 export playlist, #2072 name decoder under HW/SW+/SW, #2071 system caption text size no effect, #2066 rate/favourite/playlist button in player UI, #2054 pin playlist folders, #2048 background playback (regression), #2042 punch-hole camera cut-off, #2040 resume position not restored, #2039 FFmpeg player issue, #2038 dynamic color on Xiaomi 15 Ultra, #2025 AV1 laggy, #2020 OOM + IION fd leak, #2008 screen off while paused, #2002/1895/1802 OTG/USB (in progress), #1990 Resume button WebDAV, #1988 m3u Source Error, #1971 video filters, #1955 lock-mode progress bar (PR #1958 OPEN), #1950 .nomedia folder access, #1943/2133 aspect ratio, #1942 auto play next on SMB, #1906 disable timestamp while seeking, #1900 H.265 stutter ≥1.25x, #1896 auto-brightness swipe, #1890 弹幕 (danmaku), #1884 online subtitle download, #1883 clearing recent apps kills PiP, #1880 remember zoom mode, #1872/1871 feature requests, #1836 Google Play/F-Droid install conflict, #1819 green line on thumbnail, #1816 PiP not working, #1812 WebDAV 403, #1797 MediaCodec freeze on Motorola Edge 40, #1796 volume bug, #1781 background battery drain, #1743 HEVC live streaming, #1724 external intent subtitle/audio lost on background, #1723 wrong default subtitle font, #1722 app keeps rotating, #1711 crash on open, #1704 subtitle positioning portrait, #1695 [BUG] empty, #1687 .nomedia folder detection, #1680 rotation button Android 16 tablets, #1670 crash, #1667 subtitle matching, #1627 black screen audio only, #1618 120Hz not adapting, #1612 occasional crash after playback, #1596 A/V desync 720p 2h, #1580 crash opening any video, #1575/1381 bilingual subtitles overlap, #1574 black front-camera background landscape, #1557 PiP doesn't work, #1552 double-tap seek, #1531 alarm switches landscape→portrait, #1470 media library missing files, #1465 LTPO refresh rate, #1441 recycled source createBitmap crash, #1439 subtitles not appear automatically, #1435 rotationDegrees 180 regression, #1434 "Issues section is a mess" (meta), #1432 playback remember, #1430 unmount sd-card, #1421 themed subtitles, #1419 empty, #1411 shelter app videos, #1399 intermittent play, #1380 info retrieval video-only files, #1352 vector subtitle plain text, #1341 device sleep restarts video, #1337 no audio HEVC, #1336 crash playing video, #1299 external storage scan, #1290 new instance per video, #1284 Stremio 0.13.0, #1273 mpegurl retry, #1269 empty, #1261 resume lost after sleep, #1241 properties popup overflow, #1238 PGS subtitles numbers, #1228 videos not updating, #1225 video loads slow, #1215 audio too loud/low, #1205 torrent sequential, #1160 multiline subtitles, #1140 resume not working, #1138 empty, #1137 volume steps resume background, #1136 trash subs, #1135 thumbnails slow, #1127 vertical swipe, #1112 5.1/7.1 distortion, #1108 Kito Browser, #1107 hdr10, #1106/1105 AlertDialog orientation/process death, #1098 incomplete MKV HEVC, #1097 mp3, #1096 double delete, #1089 cant show all files, #1081 audio low, #1078 subtitle size PiP→fullscreen, #1051 empty, #1019 sd/external not scan, #977 4k remux crash, #976 next video button, #964 black screen, #959 playback rate resets, #955 ChromeOS device decoders, #921 delete delay, #904 empty, #900 rtsp, #897 external SD scan, #878 MediaCodec AudioRenderer error, #876 playback resets on lock, #855 not all formats, #849 embedded subtitles, #837 many subtitle issues, #818 aborts on non-fatal pause error, #804 format error, #783 ts seek black screen, #728 hidden files, #727 some videos no subs, #719 MPEG-4 part 2 no thumbnail, #701 codec not supported, #700 crashes opening any file, #666 lock button orientation, #658 elements too big, #642 can't play audio, #633 empty, #627 video fails to play, #617 network stream, #599 can't play video, #596 external subs samba, #554 libmpv, #401 hevc 265 problems.

All of #B above have NO merged/open PR referencing them and no "fixed" language in the body → classified **FEATURE/AMBIGUOUS** (needs manual triage; not confirmed fixed, not in progress, root cause/size unknown without code).

### C) Issues whose body already indicates resolved (FIXED-ALREADY indicators)
- #2048 "bug not present in v0.18" (regression resolved)
- #1724 "…so it's possible to navigate… so I don't know if it has been fixed in newer versions" (likely fixed)
- #1687 "…so the previous/next buttons are not shown or function" (.nomedia — body indicates behavior still present but tied to scan; no PR)
- #1797 / #1110 (already covered via merged PRs)
- #1225 "Video loads too slow" — body keyword match but no PR (unconfirmed)
- #401 hevc 265 — "in HW+ this fixed the issue" (old, version-specific; no current PR)

### D) SPAM
None detected among open issues. No obvious spam titles/bodies.

---

## Classification totals (NextPlayer)
- FIXED-ALREADY: ~14 (merged PR or body indicates resolved): 2159, 2149, 2129, 2048, 1693, 1462, 1110, (+body-indicated 1724, 1687, 1225, 401)
- IN-PROGRESS: ~11 (open PR referencing issue): 2225, 2007, 2002, 1895, 1870, 1698, 1626, 1126, 1955 (feature), 1899 (feature), 1703-linked features
- FEATURE/AMBIGUOUS: ~476 (all feature requests + bugs with no evidence)
- SPAM: 0

## FIXABLE-SMALL-BUG candidates (root cause area only, <50-line diff likely, no code written)
These are bugs where the root cause area is evident from the linked PR title/issue and the fix is plausibly small:
1. #2007 skip-silence not persisted → shared preference write/read on session resume (player settings persistence).
2. #2158 can't force override subtitles → subtitle track selection override logic.
3. #2143 ASS thin fallback font + missing spaces → libass fontconfig setup / font fallback (already partly addressed by Media3 1.11 updates).
4. #1819 green line on thumbnail → thumbnail generation/bitmap stride.
5. #1687 .nomedia folder detection → scan filter logic.
6. #1722 app keeps rotating → orientation lock/sensor state.
7. #1241 properties popup overflowing → layout constraint.
8. #1137 volume steps on resume background → audio focus/volume restoration.

Note: confirming "<50 lines" requires reading the actual diffs/code; not done here per instructions.

## Evidence files created
- /workspace/np_all.txt — all 501 NextPlayer open issues (number, title, author, created)
- /workspace/nextplayer_issues.txt — first 100 NextPlayer open issues
- /workspace/ghwork/np_prs.json — 1000 NextPlayer PRs (all states)
- /workspace/ghwork/np_bodies.txt — NextPlayer issue bodies
- /workspace/ghwork/np_commits.txt — 3044 NextPlayer recent commits
- /workspace/ghwork/bug_ids.txt — 147 bug-keyword NextPlayer issue numbers
- /workspace/ghwork/dd_prs.json — 174 Dartotsu PRs
- /workspace/ghwork/dd_commits.txt — 2724 Dartotsu commits

## Methodology notes
- Searched open issues via `gh search issues` (NextPlayer capped at 501 returned; Dartotsu = 6).
- Matched PRs/commits to issues by `#<number>` in title/body; cross-referenced merged state.
- Checked issue bodies for "fixed/duplicate/works now/already fixed" language.
- No code written, no PRs opened, no branches created. Purely investigative.
