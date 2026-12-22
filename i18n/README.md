# i18n

English lives in `strings.csv`. Every player-visible string goes through `tr()` or `I18nCatalog`.

## Font fallback plan

Ship one open-license UI sans and one display face that cover Latin. Add a Noto Sans SC (or equivalent OFL) fallback before any Chinese copy or Chinese-unit NumberFormat mode ships. Keep fallback fonts subsetted so the install stays under 120 MB. Record each font license in `CREDITS.md` when the files land.
