# Öppna frågor

Det som hittats vid granskning men inte rättats. Datum, var det hittades och status.

## Leverantören "irena" (vgr-controll 2026-12-10)

Rapport: `H:/R/R_claude/agent_workspace/review_2026-12-10_irena.md`.

- **Rättad 2026-12-10** (på användarens begäran; `.pxweb1_post_body()` räknar nu alltid
  om `top(n)` till koder, regressionstest i `tests/regression/` och
  `tests/testthat/test-tid-fallande.R`). Ursprunglig punkt:
  **2026-12-10, fanns före: `top(n)` i tidsvariabeln ger de första perioderna i stället
  för de senaste i API v1-tabeller där webbplatsen inte markerar tidsvariabeln.**
  `.pxweb1_metadata()` (R/pxweb1.R, raden med "some sites mark no variable as time")
  gissar då tidsvariabeln på namnet, och `.pxweb1_post_body()` skickar `top(n)` till
  serverns eget `top`-filter. Servern ser inte variabeln som tid och ger de n första.
  Exempel: IRENA, `Finance/PUBFIN_2026_H2_PX.px`, `Year = "top(2)"` ger 2000 och 2001
  i stället för 2023 och 2024. `"9999"` ger rätt år (2024), och `bottom(n)` räknas av
  paketet själv. Bekräftat på före-kopian med IRENA-adressen direkt, alltså inte orsakat
  av att `"irena"` lades till; gäller alla v1-webbplatser utan tidsmarkering.
  Förslag: skicka serverns `top`-filter bara när servern själv markerat variabeln som
  tid, och räkna annars fram koderna med `.pxweb2_time_ascending()` och
  `.pxweb2_top_bottom_codes()`, som för `bottom(n)`. Valt i stället: räkna om till koder
  för alla v1-webbplatser, eftersom paketet inte vet om servern själv markerat tiden.
- **2026-12-10, misstanke (refuter), inte prövad mot en riktig webbplats:** efter
  rättningen väljer `top(n)` perioderna i tabellens ordning, vänd om koderna eller
  namnen börjar med ett år och det första året är senare än det sista
  (`.pxweb2_time_ascending()`). En tabell med perioder som inte börjar med ett år och
  står med den senaste först skulle få de äldsta perioderna; serverns `top`-filter kan
  ha klarat det om tiden var markerad. Status: kontrollera vid nästa version om någon
  sådan tabell finns.
- **2026-12-10, fanns före, liten:** `.pxweb1_reads_folders()` kraschar med
  "non-character argument" i `strsplit` om `base_url` skrivs med versaler
  (`HTTPS://PXWEB.IRENA.ORG/...`); sett av bug-hunter när den interna funktionen
  anropades direkt. Den anropas bara med den lagrade adressen, och en adress med
  versaler i `https` avvisas tidigare som okänd leverantör, så felet nås troligen inte
  från de exporterade funktionerna (spårat, inte kört). Status: ingen åtgärd.

## Version 0.26.0, code-review (2026-12-10)

Underlag: `H:/R/R_claude/agent_workspace/pxweb2rgui_0.26.0/`.

- **Spårat, liten:** `top(n)`/`bottom(n)` för en variabel som saknas i
  `valid_values_list` ger en tom lista med koder (`R/pxweb1.R`, `.pxweb1_post_body()`,
  och `R/dst.R`, `.dst_post_body()`), och servern svarar då med ett otydligt fel. Gällde
  förut bara `bottom(n)` i API v1. Status: ge ett tydligt felmeddelande vid nästa version.
- Misstanken om perioder som inte börjar med ett år (ovan) togs också upp av
  code-review. Status oförändrad.

## Utvecklingsversionen 0.25.0.9000: nya leverantörer (2026-12-09)

Underlag: skripten och utdata i `H:/R/agent_workspace/pxweb2rgui_0.25.0_kommuner/`.

### Fanns före, inte rättat

- **Rättat 2026-12-09: tabellistan för API v1 kunde vara inaktuell eller
  ofullständig.** När webbplatsen har söktjänsten `?query=*&filter=*` byggs listan av
  sökindexet, som inte alltid stämmer med mapparna. Leverantörer där indexet visats vara
  fel läser nu mapparna i stället (`.pxweb1_folder_providers()` i R/pxweb1.R); övriga
  använder sökningen som förut. Underlag i `H:/R/agent_workspace/pxweb2rgui_tabellista/`
  (`matning.txt`, `matning_kommuner.txt`, `skillnader_slu.txt`):
  - Indexet listade tabeller som inte finns eller saknade tabeller som finns: SLU 8 och
    9 (omdöpta tabeller), Energimyndigheten 2 och 0, Karlstad 108 och 139, Linköping
    (databaserna Linkoping 4 och 345, Delomraden 17 och 233, Skolkvalitet 14 och 2,
    Enkater 11 och 15), Norrköping Inkomster 0 och 1 (`INK04.px`), Göteborg databas 1
    10 och 9 och databas 2 0 och 1.
  - Indexet stämde: Statistikcentralen, Folkhälsomyndigheten, Jordbruksverket,
    Tillväxtanalys, Konjunkturinstitutet (båda databaserna), VGR, Nordic Statistics,
    CSN, MCF, Länsstyrelsen, Helsingborg.
  Beslut 2026-12-09: först lästes alla mappar, men det tog för lång tid
  (Statistikcentralen 4 minuter mot 2 sekunder), så bara leverantörerna med fel läser
  mapparna. Börjar en annan leverantörs index visa fel märks det inte automatiskt;
  jämför med `matning.R` vid nästa version och lägg till den i listan.
  Statistikcentralens mapp "akay" (Tidsanvändning) står i databasens lista men svarar
  alltid 400. Därför sparas listan nu också när de mappar som inte gick att läsa
  svarade 400 eller 404; annars hade varje anrop läst alla mappar igen. Den varnar en
  gång per session.
  Skogsstyrelsen kunde inte kontrolleras: servern bröt anslutningen under
  TLS-handskakningen 2026-12-09, också för webbgränssnittet. Karlstad (139 tabeller),
  Linköpings tolv databaser (1 638 tabeller) och Göteborgs två första databaser (235 och
  4 tabeller) kontrollerades med mapparna: alla tabeller gick att hämta, och de är nu
  inbyggda. Status: rättat, Skogsstyrelsen behöver
  kontrolleras igen.
- **Ett svar som är en HTML-sida ger ett otydligt fel.** När Norrköpings server spärrar
  täta anrop svarar den med en HTML-sida, "Request Rejected", och paketet visar
  `lexical error: invalid char in json text`. Ett meddelande om att servern avvisade
  anropet vore tydligare. Status: öppen.

### Inte med, avsiktligt

- **Webbplatser med PxWeb vars API inte fungerar:** Uppsala
  (`statistik.uppsala.se`, 400 på alla API-adresser), Göteborgs tredje databas "3.
  Utsatta områden enligt polisens definition" (400), nhwstat (`pxweb.nhwstat.org`,
  400 på alla API-adresser, kontrollerat igen 2026-12-10, också med webbläsarens
  User-Agent), IRENA:s andra databas RE-STAT (`pxweb.irena.org`, 404) och Karlstads
  första server `pxweb.karlstad.se` (SSL-fel). Status: kontrollera igen vid nästa
  version.
- **Kulturanalys och Länsstyrelsen har bara svenska.** `/api/v1/en/` ger 400.

## Från version 0.25.0 (2026-12-09)

### Fanns före, inte rättat

- **`top(n)` och `bottom(n)` för en variabel som inte är tid ger olika svar beroende på
  API** (`.pxweb1_post_body()` i R/pxweb1.R, `.dst_post_body()` i R/dst.R). Kört
  2026-12-09:
  - PxWeb API v2 (SCB, TAB638, `Region`): `top(2)` ger de två första koderna, `bottom(2)`
    de två sista.
  - API v1 (Jordbruksverket med `År` som tid gav rätt; Helsingborg, `årtal` och
    `delområde` utan tidsroll): `top(2)` och `bottom(2)` ger båda de två första.
    `top` är serverns eget filter, och `bottom` gör paketet om till de första
    koderna.
  - Danmarks Statistik: paketet gör `top(n)` till de sista och `bottom(n)` till de första
    koderna.

  För tidsvariabeln stämmer alla överens (senaste och tidigaste). Status: **rättat
  2026-12-09**. API v2:s definition gäller nu överallt (`.pxweb2_top_bottom_codes()`):
  för andra variabler än tid är `top(n)` de första och `bottom(n)` de sista värdena.
  Tester i `tests/testthat/test-top-bottom.R`; de misslyckades på baslinjen
  (`H:\R\agent_workspace\pxweb2rgui_devel_topbottom\fore`) och går igenom nu.
- **`"9999"` ger det äldsta året när tabellen har åren i fallande ordning.** Hos
  Göteborg (`30_Manadsfolkm_MO21.px`, åren 2026 till 2013) ger `"9999"` 2013, medan
  `top(1)` ger 2026. Hittat 2026-12-09 vid kartläggningen till vignetten
  `laddningstider`. Status: **rättat 2026-12-09**. `.pxweb2_time_ascending()` läser
  ordningen, och `"9999"` och `bottom(n)` använder den. Tester i
  `tests/testthat/test-tid-fallande.R`; de misslyckades före rättningen (6 av 9)
  och går igenom nu. `from()` och `to()` följde tabellens ordning, så `from(2020)`
  gav 2020 och åren före. Rättat samma dag: i tidsvariabeln räknar
  `.pxweb2_resolve_api_wildcards()` i tidsordning; testerna i samma fil misslyckades
  före rättningen och går igenom nu.
- **`"9999"` fungerar bara när tabellen markerar en variabel som tid.** Helsingborgs
  tabeller (API v1) har `årtal` utan tidsroll, så där är `"9999"` en ogiltig kod.
  Status: öppen, beskrivet i vignetten om jokertecken.

## Från version 0.24.0 (2026-12-08)

### Fanns före, inte rättat

- **Aggregeringskoder med avslutande blanksteg** (`pxweb2_get_values()`, R/pxweb2r.R).
  SCB skickar vissa aggregeringskoder med blanksteg, t.ex. `"LA1801 "` i
  `agg_RegionLA2018`, och data-API:t kräver dem så (`"LA1801"` ger HTTP 400 "Non-existent
  value", provat live 2026-12-08). `pxweb2_get_codelist()` tar bort blankstegen, så koder
  därifrån fungerar inte i en hämtning, och valideringen stoppar `"LA1801"`. En lösning är
  att jämföra koderna utan blanksteg men skicka API:ts egen kod. Exemplet till
  `pxr_list_codelists()` använder därför koderna från `pxr_get_values()`. Status: öppen.
- **API v1: uppdateringstiden är lokal tid** (R/pxweb1.R, `pxr_table_updated()`). Tiden
  kommer från mappförteckningen och får ett `Z` som om den vore UTC, så
  `pxr_table_needs_update()` kan ta fel med en–två timmar nära gränsen. Står nu i
  `@return`. Status: dokumenterat, inte rättat.
- **Frågemallarna** (`pxweb2_query_list_template()`, `pxweb2_data_script_template()`):
  `overrides = list(Tid = c("2020", NA))` skriver texten `"NA"`, `default_value = NULL`
  ger `c()` och `overrides` med fel skiftläge (`region`) ignoreras tyst, medan `var` i
  `pxr_get_values()` är skiftlägesokänsligt. `object_name` valideras inte. Hittat av
  behavior-verifier. Status: öppen.
- **`pxr_url_to_query()`**: en tom länk, `valuecodes[Region]=` och en variabel som anges
  två gånger ger `""` respektive dubbla namn utan varning. Status: öppen.
- **Enhetlighet i `pxr_`-familjen** (consistency-checker): tre olika valideringar och
  felmeddelanden för `tab` (`.pxr_metadata`, `pxr_get_comments`, `.pxr_one_tab`),
  `pxr_get_all_tabs()` ger data.frame med svenska kolumnnamn medan de nya ger tibbles med
  engelska, `pxr_pxweb2_get_data()` har `table`/`base_url` i stället för `provider`/`tab`
  och felmeddelandet `"table_id must be supplied"` för argumentet `table`, och
  `search_str` står efter `lang`. Namnbyten är bakåtinkompatibla och kräver beslut.
  Status: kräver beslut.

### Nytt i 0.24.0, avsiktligt så här

- **`latest_period_across` jämför perioder som text** (`.pxweb2_latest_across()`). För år,
  månader (`2025M09`) och kvartal blir ordningen rätt. Koder som är löpnummer (som hos
  Jordbruksverket) kan sorteras fel, till skillnad från `.pxweb2_resolve_latest_period()`,
  som använder tabellens ordning. Står i `@param`. Status: dokumenterat.

- **`latest_period_across` och `on_all_values_invalid = "*"`**: en tabell som saknar den
  valda perioden hämtas inte, i stället för att få alla sina perioder som `"*"` annars ger.
  Följer dokumentationen för `latest_period_across` (refuter). Status: avsiktligt.
- **`.pxr_utc_text()`** ger `NA` för ovanliga ISO-former: offset med bara timmar (`+02`),
  tid utan sekunder och mellanslag i stället för `T`. Inget av de nuvarande API:erna ger
  dem (refuter). Status: öppen.
- **Felet för `latest_period_across` med en fråga i PxWeb-format** ges först när alla
  tabellers metadata har hämtats. Det kunde ges före hämtningen (refuter runda 2).
  Status: öppen.
- **Testet för backticks** prövar bara `.pxweb2_r_name()`, inte att mallarna anropar den
  (refuter; mallarna provades för hand). Status: öppen.

### Förenklingar som inte gjordes (simplify, 2026-12-08)

- `unname()` inne i `pxweb2_get_variables()` i stället för i `pxr_get_variables()`:
  skulle ändra den interna funktionens resultat för gränssnittet.
- Normalisera `discontinued` i `pxweb2_search_tables()` i stället för i `.pxr_tabs()`:
  ändrar en intern funktion som katalogen i gränssnittet också använder.
- Gemensam jämförelse för `needs_update` med den interna `pxweb2_table_needs_update()`.
  Inaktuell: den interna funktionen användes inte och togs bort 2026-12-09.
- Slå ihop `.pxr_one_tab()` och `.pxr_tabs_arg()`: felmeddelandena skiljer sig avsiktligt.
- Parallella HTTP-anrop i `pxr_table_exists()`/`pxr_table_updated()`: skonar servrarna.
- `.pxweb2_time_codes()` kunde läsa `metadata$role$time` direkt i stället för att anropa
  `pxweb2_get_variables()`: liten vinst, och rollen härleds på samma sätt där.
