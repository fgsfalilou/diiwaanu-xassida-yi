# Démarrage — Site Diiwaanu Xassida Yi

Site statique, sans backend ni publicité. GoatCounter compte les visites du site sous forme agrégée, sans cookie ni identifiant persistant. 38 pages, 38 URL dans le sitemap.
Dépôt public : `https://github.com/fgsfalilou/diiwaanu-xassida-yi` · branche `master`.
Site en ligne : `https://www.diiwaanu-xassida-yi.com/`.

## Reprise sur un autre PC

```powershell
git clone https://github.com/fgsfalilou/diiwaanu-xassida-yi.git
cd diiwaanu-xassida-yi
dart run tools/audit_site.dart
```

Aucune compilation n’est nécessaire. Ouvrez simplement le dossier comme espace de travail dans OpenCode.
Pour un aperçu local : `dart run tools/serve_site.dart`, puis `http://127.0.0.1:8765/`.

Dernière vérification audio : 590 MP3 sur R2, 116 audios de Serigne Abdou Rahmane Mbacké et 268 audios de Serigne Sam Mbaye lus en streaming depuis Xassaid; aucun fichier audio externe copié. 1 470 entrées de recherche et 306 interprètes renseignés.

La page `prieres.html` a été retirée le 28 novembre 2026 : les heures de prière, la Qibla et le widget restent dans l’application uniquement. Les liens, l’entrée de recherche et l’URL du sitemap ont été supprimés.

## Règles à respecter

- Polices : `"Times New Roman", Times, serif` partout, sauf la calligraphie arabe `Amiri Site`.
- UTF-8 explicite, textes ≥ 16 px, cibles tactiles ≥ 48 px.
- Orthographe **khassaïdes** en prose ; `Diiwaanu Xassida Yi` inchangé.
- URLs canoniques, OG et sitemap en `https://www.diiwaanu-xassida-yi.com`.
- Cache des assets : `?v=biblio93` sur toutes les pages. `biblio94` est la prochaine version à utiliser. Le passage à `biblio86` donne **un seul fond au menu déroulant** : l’image `prayer_background.jpg` n’est appliquée qu’au panneau `.menu-panel`, plus aux liens ni au bouton de fermeture (devenus transparents, avec simple bordure et survol doré). Le passage à `biblio85` avait renforcé le doré du motif islamique (opacité des traits 16 % → 22 %, points 14 % → 20 %) pour le rendre plus visible, toujours uniquement sur le fond vert général en tuiles de 96 px : aucune zone avec du texte ni aucun cadre n’est modifié. Le passage à `biblio84` avait ajouté le motif (`assets/islamic-pattern-gold.svg`) sur ce fond. Le passage à `biblio83` avait assombri le vert du fond général (`--paper: #043B2E` au lieu de `#064E3B`), sans toucher aux zones avec du texte ni aux cadres. Le passage à `biblio82` retire la photo `sections_background.jpg` (33343) des cinq grands blocs de l’accueil : les palettes et cartes ont déjà leur propre image de fond, donc plus aucune image empilée sous elles ; les marges laissent voir le fond émeraude général. Le passage à `biblio81` met le **fond général de la page** en vert émeraude sombre : les zones avec du texte et les cadres gardent leur fond bleu nuit d’origine (`--paper-2`, `--night` et dégradés), conformément à la demande du 30 novembre 2026. Le passage à `biblio80` avait corrigé les deux derniers défauts révélés par Lighthouse : le groupe dupliqué de la bande d’infos est `inert` avec des liens `tabindex="-1"` (plus de focus caché), et les boutons Taalif/Rajaz/FATWA de l’accueil n’ont plus d’`aria-label` redondant : leur nom accessible vient de leur texte visible (chiffre et calligraphie arabe inclus). Le passage à `biblio79` place le lecteur Xassida Lyrics à gauche et la playlist à droite sur grand écran (aucun bouton « Lire » recouvert), garde le lecteur fixe sur téléphone, replie météo/change de la bande d’infos et ajoute un bouton « ✕ » pour masquer la bande (choix mémorisé, avec bouton « INFOS » pour la retrouver). Le passage à `biblio78` avait déjà retiré le lecteur collant sur PC ; `biblio76` avait accompagné la rubrique Xassida Lyrics et le nouveau fond des cinq blocs nommés de l’accueil. Toute modification CSS/JS/HTML du site doit incrémenter cette valeur.
- Audit Lighthouse du 30 novembre 2026 sur la page d’accueil : **Accessibilité 96 → 100**, Bonnes pratiques 100, SEO 100. L’outil est disponible dans OpenCode via le navigateur intégré (`browser.lighthouse`) et doit être relancé après chaque modification d’interface.
- Formulaires en `mailto:beguefallou@gmail.com`, sans backend ni suivi.
- Les contenus externes existants (AdSense, GTM, réseaux sociaux, IBM Plex) ne sont pas repris. GoatCounter est le seul compteur autorisé, pour les visites agrégées.

## Contenu ajouté en novembre 2026

- `index.html` : bloc « À la une » (3 actualités) et « Agenda à venir » (3 repères).
- `agenda.html` reprend la fiche mouride complète `Calendrier mouride .png` fournie dans la galerie du téléphone : dix Magal, leur lieu, leur histoire et « Comment vivre un Magal ? ». Les dates hijri indiquées donnent des repères calculés (2027) avec le réglage Touba (+1 jour) ; les autres restent « Date annoncée localement ». L’application affiche la même fiche dans l’onglet « Événements ».
- `voie-mouride.html#sous-rubriques` : Khalifes, famille, disciples, exils, Sanoussi, témoignages
  (liens vers les chapitres réels de `xam-yoonwi.html`).
- `audio.html` : playlist générale de 590 MP3 via R2, 116 audios Xassaid en direct sur `serigne-abdou-rahmane-mbacke.html` et 268 sur `serigne-sam-mbaye.html`; aucun MP3 externe copié, recherche par titre/interprète et filtres par événement ou collection; aucun MP3 externe copié.
- `recherche.html` + `assets/js/search-data.js` : 1 470 entrées générées (pages, livres, audio, conférences, chaînes et page Xassida Lyrics), recherche 100 % locale.
- `conferences.html` : page dédiée aux conférences de Serigne Moustapha Saliou. Un seul lecteur, 22 pistes compactes, photo éclaircie `assets/conferences/serigne-moustapha-saliou-clair.jpg` en fond et portrait net en haut. `voie-mouride.html#conferences` renvoie désormais vers cette page.
- `conferences-saliou-sow.html` : trente-six conférences de Serigne Saliou Sow, même structure que `conferences.html` (photo dédiée, un seul lecteur, playlist R2 `CONFERENCES_SALIOU_SOW/`, aucun téléchargement).
- `conferences-bousso-seck.html` : quatorze conférences de Serigne Bousso Seck, même structure que `conferences.html` (photo fournie dans le dossier audio, un seul lecteur, playlist R2 `CONFERENCES_BOUSSO_SECK/`, aucun téléchargement).
- `conferences-bassirou-mbacke.html` : cent trente conférences de Serigne Bassirou Mbacke Xelcome, même structure que `conferences.html` (photo fournie dans le dossier audio, un seul lecteur, playlist R2 `CONFERENCES_BASSIROU_MBACKE/`, aucun téléchargement).
- `conferences-djily-mbacke.html` : dix conférences de Serigne Djily Mbacke, même structure que `conferences.html` (photo fournie dans le dossier audio, un seul lecteur, playlist R2 `CONFERENCES_DJILY_MBACKE/`, aucun téléchargement).
- `rajaz.html` : 230 khassaïdes chantées par un seul interprète, regroupées par interprète avec filtre local et lecteur unique sur R2 `RAJAZ/` ; aucun téléchargement.
- `fatwa.html` : 61 questions-réponses sur la religion, regroupées par auteur (`Serigne Mbacke A. Rahmane`, 30, et `Serigne Cheikhouna MBACKE Abdoul Wadoud`, 31), avec filtre local, recherche et lecteur unique sur R2 `FATWA/` ; aucun téléchargement.
- `xassida-lyrics.html` : vingt vidéos de khassaïdes hébergées sur R2 sous le préfixe `XASSIDA_LYRICS/` (`XASSIDA_LYRICS/xassida_lyrics_-_01.mp4` … `_20.mp4`), regroupées dans un seul lecteur `<video controls preload="none">`, avec filtre local et posters stockés dans `assets/lyrics/poster-01.jpg` … `poster-20.jpg`. Aucune lecture automatique, aucun iframe, aucun MP4 dans le dépôt, aucun téléchargement ; les titres du manifeste `tools/r2/xassida_lyrics_manifest.json` sont conservés tels quels, seul le suffixe `#khassida` a été retiré. L’upload est assuré par `tools/upload_xassida_lyrics_to_r2.ps1` dans le dépôt privé de l’application (non exécuté ici). Dans le menu, l’entrée « Xassida Lyrics » remplace l’ancien lien latéral « XAM YOONWI » du sous-menu « La Voie Mouride » ; « XAM » reste accessible uniquement via l’icône `.header-xam` en haut de chaque page, et le `<noscript>` garde les deux liens.
- `xassida-lyrics.html` : sur grand écran, le lecteur reste fixe à gauche et la playlist défile à droite, sans recouvrement des boutons « Lire » ; sur téléphone, le lecteur reste fixe au-dessus de la liste. L’introduction ne dit plus « lecteur ci-dessus ».
- Bande d’informations présente sur les 38 pages : météo et change repliés derrière le bouton « + », bouton « ✕ » pour masquer la bande, choix mémorisé dans `localStorage` et bouton « INFOS » pour la réafficher. Aucun appel réseau ajouté.
- Portraits FATWA : `assets/fatwa/serigne-mbacke-a-rahmane.png` (245×305) et `assets/fatwa/serigne-cheikhouna-mbacke-abdoul-wadoud.png` (330×245), fournis dans les dossiers source et affichés sur `fatwa.html` sans recadrage (`object-fit: contain`). L’application reste inchangée : son AAB est en attente de vérification chez Google.
- `index.html` : la nouvelle photo fournie (`assets/home_background.jpg`, 2096×1184) remplace le fond de l’accueil uniquement, avec un voile bleu nuit/or. Les autres pages gardent `assets/prayer_background.jpg` (Grande Mosquée de Touba).
- `index.html#fonctionnalites` : les neuf cartes de présentation utilisent toutes la même photo de la Grande Mosquée de Touba prise dans la galerie du téléphone (`assets/Fondecrandespallettes.jpg`, tirée de `DCIM/Screenshots/Fondecrandespallettes.jpg`), avec le même voile bleu nuit pour garder le texte lisible. Aucune autre capture n’est utilisée pour ces cartes ; le fond est décoratif et n’ajoute aucun appel réseau.
- `index.html` : dans **les cinq blocs nommés par l’utilisateur** — « Bibliothèque / Les khassaïdes d’abord », « Trois pas pour entrer dans la voie mouride », « Khassida du jour », « Agenda / Prochains repères mourides » et « Ce que contient l’application / L’essentiel fonctionne sans connexion » — la photo `assets/sections_background.jpg` (33343) n’est **plus utilisée depuis `biblio82`** : les panneaux de titre et les cartes ont déjà leur propre image de fond, donc on évite deux images empilées. Les marges et espaces vides laissent voir le fond émeraude général ; les zones avec du texte gardent leur fond bleu nuit d’origine. Le fichier reste dans `assets/` sans être chargé.
- Depuis `biblio84`, le fond vert général porte un motif islamique doré discret en SVG local (`assets/islamic-pattern-gold.svg`) : étoile à huit pointes (deux carrés superposés) et petits points d’or, répétés en tuiles de 96 px. Aucun appel réseau, aucune image sous les textes ou les cartes.
- Palette du 28 novembre 2026 : inspirée de la capture « bleu de nuit » de la galerie, tout le site passe en bleu nuit (`#0A1029`, `#050A1C`) avec accents or et textes clairs. Les photos et la lisibilité des cartes restent préservées.
- `conferences-moustapha-fatma.html` : huit conférences de Serigne Moustapha Mbacke Gainde Fatma, même structure que `conferences.html` (portrait fourni, un seul lecteur, playlist R2 `CONFERENCES_MOUSTAPHA_FATMA/`, aucun téléchargement).
- `conferences-mame-mor-mbacke-amdy.html` : seize conférences de Serigne Mame Mor Mbacke Amdy, même structure que `conferences.html` (portrait fourni, un seul lecteur, playlist R2 `CONFERENCES_MAME_MOR_MBACKE_AMDY/`, aucun téléchargement).
- `index.html` : huit boutons mourides dans l’ordre « Info mouride », « Xam sa serigne », « Xam sa diine », « Galerie mouride », « Taalif », « Conférences », « Rajaz » et « FATWA » (Rajaz après le sous-menu Conférences, FATWA juste après Rajaz). Le bouton « Rajaz » ouvre `rajaz.html` (230 pistes, filtre par interprète, lecteur unique). Le bouton « Taalif » ouvre `taalif.html`, avec une calligraphie arabe `تأليف` en filigrane doré. Le bouton « Conférences » ouvre un sous-menu local avec sept entrées : « Serigne Moustapha Saliou » (`conferences.html`, 22 MP3, préfixe R2 `CONFERENCES/`), « Serigne Saliou Sow » (`conferences-saliou-sow.html`, 36 MP3, préfixe R2 `CONFERENCES_SALIOU_SOW/`) et « Serigne Bousso Seck » (`conferences-bousso-seck.html`, 14 MP3, préfixe R2 `CONFERENCES_BOUSSO_SECK/`) et « Serigne Bassirou Mbacke Xelcome » (`conferences-bassirou-mbacke.html`, 130 MP3, préfixe R2 `CONFERENCES_BASSIROU_MBACKE/`) et « Serigne Djily Mbacke » (`conferences-djily-mbacke.html`, 10 MP3, préfixe R2 `CONFERENCES_DJILY_MBACKE/`) et « Serigne Moustapha Mbacke Gainde Fatma » (`conferences-moustapha-fatma.html`, 8 MP3, préfixe R2 `CONFERENCES_MOUSTAPHA_FATMA/`) et « Serigne Mame Mor Mbacke Amdy » (`conferences-mame-mor-mbacke-amdy.html`, 16 MP3, préfixe R2 `CONFERENCES_MAME_MOR_MBACKE_AMDY/`) ; lecteur unique et aucun téléchargement.
- `taalif.html` : texte intégral de `assets/pdf/xarnubi.pdf` extrait du PDF natif (36 feuillets, 1079 vers), mis en page en bleu nuit et or avec palette visible, saut entre feuillets et lien discret vers le PDF source. Seules les coupures de ligne évidentes et la ponctuation typographique ont été rétablies.
- `index.html#accueil-rubriques` : la bibliothèque des khassaïdes est le bouton principal, suivi des huit boutons mourides et de huit raccourcis du menu (arabe, français, wolof, anglais, audio, nafilas, 99 Noms, recherche). Le bloc « En direct » et ses sept aperçus YouTube ont été retirés de l’accueil le 28 novembre 2026 ; ils restent sur `media.html#direct-youtube`. Les trois vidéos de présentation avaient été retirées du site le 27 novembre 2026.
- Vidéos de présentation : sections supprimées de `index.html` et `media.html`, entrées retirées de la recherche et trois MP4 supprimés du préfixe R2 `VIDEOS/`. Aucun lecteur vidéo, aucun iframe, aucun appel tiers.
- `media.html#direct-youtube` : sept chaînes mourides en aperçus cliquables ; miniatures stockées dans `assets/youtube-previews/`, téléchargées une seule fois. Un clic ouvre YouTube dans un nouvel onglet : aucun lecteur intégré, aucun appel à Google au chargement de la page.
- `index.html` : huit boutons mourides juste au-dessus de la grille « À la une », le sixième ouvrant le sous-menu des conférences et le septième (« Rajaz », numéro 08) ouvrant `rajaz.html` et le huitième (« FATWA », numéro 09) ouvrant `fatwa.html`.
- `voie-mouride.html#infos-mourides` : quatre sections « Info mouride », « Xam sa serigne », « Xam sa diine » et « Galerie mouride » (portraits ronds cerclés d’or, lightbox sans dépendance).
- `voie-mouride.html#info-mouride` : repères biographiques sur Cheikh Ahmadou Bamba (1853-1927), rédigés à partir de sources ouvertes (Wikipédia, Britannica) et reliés au chapitre 2 de XAM YOONWI ; l’entrée « La Voie Mouride » de `assets/js/search-data.js` a été enrichie des mêmes repères.
- `index.html` : bloc « Commencer ici » (trois étapes vers les pages déjà présentes) et bloc « Khassida du jour » (une piste mise en avant pour la date du jour, issue de la sélection locale, lecteur R2 unique, aucun autoplay ni téléchargement).
- `faq.html` : huit questions courtes, rédigées pour ce projet, sur les PDF, l’audio en ligne, le fonctionnement hors ligne, le GPS, les prières dans l’application, la correction des textes et le contact.
- `intervenants.html` : index statique des intervenants (40 entrées Rajaz dont « Sans interprète indiqué », 7 séries de conférences, 2 auteurs FATWA et aperçu de 23 pistes audio parmi 974), avec liens vers les filtres déjà présents. Aucun CSS, aucun JS et aucun lecteur supplémentaire.
- Bande d’informations défilante sur les 38 pages, au tout début de la page avant l’en-tête et fixe en haut pendant le défilement (`position: sticky`, `z-index: 35`) : elle reste visible en permanence et le contenu de la page passe dessous. Visible immédiatement sur mobile, sans défilement ; `scroll-padding-top` décale les ancres pour qu’un titre ne soit pas masqué. Style modernisé le 29 novembre 2026 : fond blanc, badge rouge « INFOS », liseré rouge, texte sombre en police sans-serif réservée à la bande. Six rubriques colorées : intervenants en bleu nuit, météo en bleu, change en rouge, agenda en violet, chiffres en gris et khassida du jour en vert. Boucle portée à 60 s pour laisser le temps de lire, bouton pause de 48 px sans JavaScript, pause au survol/focus et arrêt complet si « réduire les animations » est demandé. Aucun appel réseau.
- Informations affichées : météo détaillée de Touba (température, état du ciel, vent, humidité, heure et date, Open-Meteo) ; taux indicatif USD → XOF (exchangerate-api, avec sa date), présenté comme indicatif et non comme le cours du marché au Sénégal ; prochain repère calculé de l’agenda (6 janvier 2027, Isra et Miraj / Kazu Rajab) ; 236 conférences, 20 vidéos Xassida Lyrics, 590 pistes générales + 116 audios de Serigne Abdou Rahmane Mbacké + 268 de Serigne Sam Mbaye, 40 intervenants et 1 470 entrées de recherche. Les liens « Intervenants », « Agenda », « 20 vidéos Xassida Lyrics » et « 590 pistes générales + 116 audios dédiés à Serigne Abdou Rahmane Mbacké · recherche par titre et interprète · événements et collection » sont cliquables. La météo et le taux ne sont pas récupérés depuis un service tiers pendant la visite ; les MP3 sont sollicités depuis R2 ou Xassaid uniquement au lancement de la lecture.
- `tools/refresh_live_info.dart` récupère la météo et le change côté serveur, remplace les constantes `meteoInfo` et `changeInfo`, synchronise les pages avec `dart run tools/update_ticker.dart --no-bump` puis pousse les deux dépôts. Une tâche OpenCode planifiée l’exécute toutes les 15 minutes. Si les valeurs affichées sont identiques, aucun commit n’est créé. Le cache des assets n’est pas incrémenté lors de ces mises à jour de texte ; seules les modifications CSS/JS imposent un bump. Journal : `%TEMP%\\opencode\\ticker_refresh.log` (hors dépôt).
- `assets/js/site.js` remplit la rubrique « Khassida du jour » avec le même titre que celui choisi sur l’accueil, à partir de la sélection quotidienne locale de 23 pistes; les 974 pistes sont réparties entre la playlist générale et les deux pages dédiées ; aucun nouvel appel réseau. Les autres rubriques restent du texte statique.
- Pour modifier manuellement les informations, changer les constantes `siteInfo`, `agendaInfo`, `chiffresInfo` et `khassidaInfo` dans `tools/update_ticker.dart` puis lancer `dart run tools/update_ticker.dart` depuis la racine du site. L’outil met à jour les 38 pages, les générateurs, le miroir `store/site/`, le mémo de l’application et incrémente le cache. Pour une mise à jour de texte sans bump, ajouter `--no-bump` (utilisé par la tâche automatique). `chiffresInfo` a été édité manuellement ici ; le script n’a pas été exécuté.
- Navigation déployée sur les 38 pages, avec menu, `noscript` et pied de page synchronisés : une seule entrée « Xassida Lyrics » par menu (sous-menu « La Voie Mouride »), aucun « XAM YOONWI » dans le menu latéral, une seule icône `.header-xam` visible en haut.

## En attente

- **Conférences _23 à _29 abandonnées** : les 7 MP3 `s._moustapha_saliou_-_23.mp3` … `_29.mp3`
  ne seront pas récupérés (décision du 28 novembre 2026). La série de Serigne Moustapha Saliou reste
  définitivement à **22 pistes** dans `conferences.html`, `assets/conferences.json`, le sitemap,
  `assets/js/search-data.js` et l’audit. Aucun emplacement réservé ni lien mort n’est à prévoir.
- **Chaînes YouTube supplémentaires** : abandonné le 30 novembre 2026, aucune chaîne ne sera ajoutée. Les sept aperçus existants restent en place.
- Search Console : `sitemap.xml` soumis et réglé le 30 novembre 2026 (36 URL confirmées).
- Ancien token Cloudflare `diiwaanu-xassida-yi.com` (`cfut...c7da`, permission `Zone.DNS`) : révoqué le 30 novembre 2026 ; la page « User API tokens » affiche désormais « No API tokens ». Le token R2 (`R2 Account Token`, `Workers R2 Storage Bucket Item Write`) reste actif.

## Régénération des pages partagées

Les deux pages générées depuis l’application sont `nafila-du-jour.html` et `99-noms.html`.
Depuis le dépôt privé `khassida_app` :

```powershell
dart run tools/generate_site_pages.dart
Copy-Item store\site\nafila-du-jour.html <chemin>\diiwaanu-xassida-yi\nafila-du-jour.html -Force
Copy-Item store\site\99-noms.html <chemin>\diiwaanu-xassida-yi\99-noms.html -Force
```

Puis, depuis la racine du site : `dart run tools/audit_site.dart`.

## Outils locaux

- `tools/audit_site.dart` : liens, ancres, doublons, cache, sitemap, playlist, recherche (chemin relatif au dépôt).
- `tools/serve_site.dart` : serveur local sans dépendance (port 8765).
- `tools/build_site_updates.dart`, `tools/build_site_sections.dart`, `tools/build_site_mouride.dart`,
  `tools/build_site_youtube.dart`, `tools/build_site_videos.dart` et `tools/build_site_youtube_previews.dart`, `tools/build_site_home_videos.dart` : scripts historiques des ajouts de novembre 2026 ;
  leurs chemins sont codés en dur pour la machine d’origine et doivent être adaptés avant réutilisation.

## Déploiement et liens

- `git push origin main` et `git push origin master` : propagation GitHub Pages en quelques minutes.
- Lien anti-cache : ajouter `?voir=<date>` à l’URL (ex. `?voir=20261126g`).
- Audio : bucket R2 `khassida-pdf`, domaine `https://pub-f07ad970b3b84dfa8539a6cf6ce3f5b3.r2.dev`, préfixes `AUDIO/` et `FATWA/`.
- Vidéos : préfixe `VIDEOS/` vidé le 27 novembre 2026 (trois MP4 supprimés). Depuis cette passe, seul le préfixe R2 `XASSIDA_LYRICS/` contient vingt MP4 (`xassida_lyrics_-_01.mp4` … `_20.mp4`) ; aucun fichier vidéo n’est stocké dans le dépôt ni dans le miroir.
- Identité : Mouhamadou Falilou Seye · `beguefallou@gmail.com` · WhatsApp `+1 301 857 8776`.
- Confidentialité : `https://fgsfalilou.github.io/khassida-privacy/`.

## À finaliser hors du dépôt

- Search Console : réglé le 30 novembre 2026 (propriété vérifiée et `sitemap.xml` soumis).
- Google Play : justificatif d’identité au nom de `Mouhamadou Falilou Seye` et cartes bancaires réglés le 30 novembre 2026.
- Plus aucun point hors dépôt en attente au 30 novembre 2026 : Search Console, Google Play (identité et cartes) et ancien token Cloudflare sont réglés.
