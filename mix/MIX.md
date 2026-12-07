# MIX.md — journal du mix

## Base

- Courante : **b13045 (330e9e899)**, demandée par le propriétaire le
  2026-12-07, sur mix/wip-b13045 (depuis mix/gfx1101 = mix-b13017-r5 + MIX.md)
  — 28 commits amont depuis b13017, dont ggml-org/llama.cpp#33698 (cache MoE :
  lectures directes O_DIRECT pipelinées des experts téléversés, anneau de
  tranches épinglées), ggml-org/llama.cpp#33612 (experts host épinglés avec le
  cache MoE et -lm auto), ggml-org/llama.cpp#33707 (fusion SIGMOID -> SCALE ->
  DSV4_HC_POST pour qwen4exp), ggml-org/llama.cpp#32867 (voie DPP HIP pour
  warp_prefix_inclusive_sum), ggml-org/llama.cpp#33618 (MUL_MAT_ID et ADD_ID
  sautent les ids -1), ggml-org/llama.cpp#33791 (im2col CUDA plus rapide aux
  petits IC*KH*KW), ggml-org/llama.cpp#33931 et ggml-org/llama.cpp#33933
  (serveur) ; reste hors pile (Metal, SYCL, Vulkan, Hexagon, UI, CPU SVE).
  Aucune couche pr: ouverte n'y entre. Essai de merge à blanc (merge-tree) :
  2 fichiers en conflit, src/llama-moe-cache.cpp (ajouts des deux côtés au
  même endroit : nos aides de déduplication des boucles contre le lecteur
  O_DIRECT de ggml-org/llama.cpp#33698) et tests/test-backend-ops.cpp (nos
  cas q8_1 partagé et mat-vec multi-colonnes contre les cas ids -1 et
  F8_E4M3 amont) : tous gardés. Chevauchement sans conflit textuel vérifié :
  mmvq.cu (amont : ids -1 dans les noyaux ; nous : cache q8_1 côté hôte).
  Ligne écrite avant le merge. Merge --no-ff 6e839d807 (tag banc-20261207-b13045) ;
  nos couches identiques fichier par fichier avant et après (diff contre la
  base) ; build recette prod vert. Porte de build (banc/gate-b13045.sh,
  2026-12-07, témoin prod mix-b13017-r5 = 48dd80a9) [bon] : test-backend-ops
  ROCm0 24080/24080 ; run-banc à ±0,4 % sur 5 préréglages, Qwen3.6 -1,7 %
  (plages chevauchantes, dans le bruit) ; Qwen4 : texte glouton de la session
  candidate de la porte différent, divergence ponctuelle (relancé sur le même
  binaire : texte identique à mix-b13017-r5) ; en échantillonnage de prod (ABBA, 16 reps) tg
  +2,8 %, étapes par seconde +1,5 %, acceptation MTP 49,1 -> 50,4 % ; VRAM
  libre égale ; llama-bench, vision et fumée serveur normaux. Intégrée à
  mix/gfx1101 par avance rapide après accord du propriétaire le 2026-12-07 ;
  tag mix-b13045-r1, mis en production le même jour.
- Précédente : **b13017 (f5e106b4e)**, demandée par le propriétaire le
  2026-12-05, sur mix/wip-b13017 (depuis mix/gfx1101 = mix-b13000-r2 + MIX.md)
  — 17 commits amont depuis b13000, pour deux correctifs qwen4exp : #33702
  (b13004, eh_proj du MTP en un seul matmul sur flux et jetons : surcoût du
  prefill avec MTP réduit) et #33778 (b13005, issue #33723 : hnorm du MTP en
  une RMS sur hc*n_embd au lieu de par flux ; profondeur 1 inchangée,
  acceptation meilleure aux positions auto-alimentées). Aussi : #29143
  (qwen35/qwen35moe, élagage d2t du vocabulaire du brouillon MTP), #33734
  (rognage précoce, autres architectures), #33448 (HIP Vega20), reste hors
  pile. Essai de merge à blanc (merge-tree) : aucun conflit. Ligne écrite
  avant le merge. Merge --no-ff 5e8fdb235 (tag banc-20261205-b13017), aucun
  conflit, qwen4exp.cpp identique à l'amont ; build recette prod vert. Porte
  de build (banc/gate-b13017.sh + banc/suivi-b13017.sh, llama-mix-notes,
  2026-12-05, témoin prod mix-b13000-r1 = 98c017e0) [bon] : test-backend-ops
  ROCm0 23261/23261 ; run-banc 7 préréglages neutres (±1,6 %) ; Qwen4 : cible
  identique en glouton, acceptation MTP 49,2 -> 50,6 % en échantillonnage de
  prod (ABBA, 16 reps), profondeur 3 toujours -10 % ; llama-bench Inkling
  neutre, Qwen3.6 --n-cpu-moe 40 de signe changeant entre deux passes (bruit,
  aucun commit sur ce chemin) ; vision et fumée serveur correctes. Intégrée à
  mix/gfx1101 par avance rapide après accord du propriétaire le 2026-12-05 ;
  tag mix-b13017-r1 (arbre de code identique à 5e8fdb235, seul MIX.md
  diffère), mis en production le même jour (apporte aussi la couche #26130 +
  breakdown d'arrêt de r2, jamais déployée jusque-là).
- Précédente : **b13000 (8b8de44c2)**, demandée par le propriétaire le
  2026-12-04, sur mix/wip-b13000 — 73 commits amont depuis b12927, dont #33504
  (fusion short conv avec past en cellule d'état : remplace notre couche
  602ad3579, retrait par revert ab0b6112f avant le merge), #33507 (depth_mix
  Inkling 2 en float4), #33389 et #33463 (CONCAT CUDA), #33000 et #33600 (ops
  internes), #33190 (BF16 refusé dans supports_op), #30523 (lot > n_batch ou
  n_ubatch : erreur au lieu d'un abort). Essai de merge à blanc : 2 fichiers en
  conflit (fusion.cu, ggml-cuda.cu) ; après le revert, un seul : supports_op
  ARGSORT de ggml-cuda.cu — garde F32 amont gardée, macro
  GGML_CUDA_USE_CUB_ARGSORT de notre couche af678a5a8 (hipCUB) gardée (amont :
  GGML_CUDA_USE_CUB). Merge --no-ff bba4ae647 (tag banc-20261204-b13000), build
  recette prod vert. Porte de build (banc/gate-b13000.sh, llama-mix-notes,
  2026-12-04, témoin prod mix-b12927-r1 = 9f67699a) : test-backend-ops ROCm0
  23221/23221 ; run-banc 6 préréglages neutres (±2 %) sauf Inkling q2-131k tg
  +2 % (36.23 -> 37.0 t/s) et Qwen3.6 MTP en légère hausse ; llama-bench Inkling
  tg128 +2.8 % (43.16 -> 44.37), d4096 +2.7 %, Qwen3.6 tg à profondeur neutre ;
  VRAM et acceptation MTP inchangées ; fumée serveur correcte. Deux écarts de
  texte de la porte, relancés le 2026-12-04 (banc/relance-b13000.sh) : vision
  Gemma 4 — vision-img.sh échantillonnait à température 0,1 ; à température 0,
  deux démarrages par bras donnent des textes identiques entre bras et entre
  démarrages (pas de régression) ; Qwen3.8 @96k — le témoin diverge déjà de
  lui-même d'un démarrage à l'autre (deux reps identiques dans une session,
  textes différents entre sessions, dans les deux bras) : bruit de
  non-déterminisme entre démarrages, cause non expliquée, identité numérique
  des bras non démontrée par ce test (seul un KLD le pourrait).
- Précédente : **b12927 (765002119)**, demandée par le propriétaire le
  2026-12-02, sur mix/wip-b12927 — 63 commits amont depuis b12864, dont
  #33373 (rejeu des points de reprise à temp 0 : déjà en couche « pr: »,
  retrait par la base), #32930 (noyau MMA FA pour l'attention sans masque sur
  RDNA, encodeurs vision), #32520 et #33427 (K/V par kv_rows dans le noyau FA
  vec, conversion f16), #33187 (soft_max / sum_rows un fil par ligne courte),
  #33140 (get_rows), #33305 (API du modèle de décision). Pas dedans : #33504
  (fusion short conv avec past en cellule d'état, fusionnée après le tag) —
  notre couche 602ad3579 reste jusqu'à la base suivante. Ligne écrite après le
  merge (écart à l'étape 1 du cycle, sans effet : aucun pin rejoué). Merge
  --no-ff 11ba56388 (tag banc-20261202-b12927) : 3 fichiers, 4 blocs, détail
  au message ; build recette prod vert sans conflit sémantique. Porte de build
  (banc/gate-b12927.sh, llama-mix-notes, 2026-12-02) [bon] : test-backend-ops
  ROCm0 23147/23147 ; run-banc 6 préréglages neutres (±2 %), MTP et VRAM
  inchangés ; llama-bench neutre ; encodeur vision Gemma 4 -32 % (#32930),
  transcription gloutonne identique. Intégrée à mix/gfx1101 par avance rapide
  après accord du propriétaire le 2026-12-02 ; tag mix-b12927-r1 (arbre de code
  identique à 11ba56388, seul MIX.md diffère).
- Précédente : **b12864 (2924a0e26)**, choisie par le
  propriétaire le 2026-11-30 — 63 commits amont depuis b12801, dont
  ec3dac264 (#32215, DPP, déjà en couche amont : retrait par la base),
  #30139 (lecture en place des états récurrents), #33178 (API du biais FA),
  #30370 (FA tile creuse GCN), #28898 (échelles fp8/nvfp4), #33133 (cache MoE
  multi-backend). Essai de merge à blanc : 7 fichiers, 16 blocs en conflit.
  Décision du propriétaire (2026-11-30), avant le merge : lecture en place des
  états récurrents — l'amont #30139 l'emporte, retrait du commit rdna3
  ee09feff8 (revert f862b0cbb). Merge 29c3861f8 (11 blocs + 2 conflits
  sémantiques vus au build, détail au message). Intégrée à mix/gfx1101 par
  avance rapide après accord du propriétaire le 2026-11-30 ; tag mix-b12864-r1.
- Précédente : **b12801 (2a335259c)**, choisie par le propriétaire le
  2026-11-27, sur mix/wip-b12801 — 78 commits amont depuis b12723, dont
  #33060 (fusions CUDA Inkling 2 : short conv, depth mix, contrôleur de
  boucle, clip L2, SiTU), #33073 (DFlash2 Inkling), #33045 (FA tile DKQ 576
  sous ROCm), #33053 (biais indexé dans le graphe Inkling 2), #33063 (FA
  avec biais indexé CUDA+HIP), #32533 (src1 BF16 de MUL_MAT). Essai de merge
  à blanc sur mix/gfx1101 : 14 fichiers, 73 blocs en conflit, surtout FA.
  Décisions du propriétaire (2026-11-27), avant tout merge : (1) biais
  indexé — l'amont l'emporte, retrait de nos deux calques (8fcc3e0fc GPU +
  graphe, b92222d86 CPU), conditions de RETRAIT atteintes ; (2) fusions —
  #33060 l'emporte, retrait des pins #402, #411, #412, #414 (verbatim, pas
  de retrait partiel ; les fusions en plus de #412 — normalisation des
  poids du routeur, add + rms_norm — à revoir seulement si le banc le
  demande). Retraits par revert sur mix/wip-b12801 avant le merge de la
  base ; banc contre mix-b12723-r2 puis accord du propriétaire avant
  mix/gfx1101.
  Posée par merge --no-ff (f6127ef44) après 8 reverts (4 pins, 2 calques
  biais indexé, 2 commits rdna3 du noyau tile) : 6 fichiers en conflit,
  résolutions au message du merge (dont le report des fusions RDNA3 dans
  fusion.cu, #33087). Build recette prod vert, test-backend-ops ROCm0
  22658/22658. Banc r21 (2026-11-27, témoin mix-b12723-r2, candidat
  banc-20261127-b12801 = 08dcda0d8, A/B alterné, builds frais) : Inkling
  q2-131k tg +17.5 %, q4-131k tg +14 % (fusions #33060 et biais indexé
  amont), prefill +1 % ; Inkling Q2 pp4096 ub 256 +4.2 % (split-K actif) ;
  Gemma 4 prefill +8 %, tg neutre ; Qwen3.6 serveur (16.9k, MTP) neutre,
  mais llama-bench tg64 -0.5 % à 8k, -3.3 % à 32k, -7.3 % à 64k de
  profondeur — coût du retrait de 47fa88cac (le cache q8_0/q4_0 repasse
  en f16 à chaque appel du noyau tile). Le report n'est pas une adaptation
  minimale : #32901 ne fournit que le chargement FP16 (chargeurs q8_0/q4_0
  à écrire dans fattn-common.cuh). Reste : décision du propriétaire sur ce
  report (avant ou après mix/gfx1101), accord du propriétaire.
  Mergée dans mix/gfx1101 (86bc48939) après accord du propriétaire le
  2026-11-27, perte Qwen3.6 à long contexte acceptée ; report des
  chargeurs q8_0/q4_0 (47fa88cac) sur #32901 demandé en couche suivante.
  Tag mix-b12801-r1.
- Précédente : **b12723 (abca69200)**, choisie par le propriétaire le
  2026-11-25, posée par merge --no-ff (a940ab925) sur mix/wip-b12723, mergée
  dans mix/gfx1101 après accord du propriétaire (c99f9b647, banc r17), tag
  mix-b12723-r1 — 53 commits amont depuis
  b12670, dont #32940 (clip Inkling 2 en l2_norm + scale), #32218 (DSpark),
  #32948 (graphe inkling2 allégé), #32500 (fusion RMS_NORM + MUL + MROPE),
  #31669 (GDN par rejeu). 7 conflits, résolutions au message du merge.
- Précédente : b12670 (239242322), posée par merge --no-ff (0e4789e95)
  le 2026-11-23 au soir — 378 commits amont, 3 conflits documentés au
  message du merge. Historique : b12292 (af6b5243d), choix 2026-11-23.
- Couple banc décidé par le propriétaire : vanilla b12670 vs
  mix-b12670-rN (tag après build gate), recette prod (FA_QUANTS=all,
  LTO, NATIVE, amdclang theRock).

## Couches

- rdna3: 15 fusions kernel (rafasmour/llama.cpp-RDNA3,
  rdna3-integration @ d0b250594), posée sur b12292.
- RETIRÉ (2026-11-24, intégration r3) — remplacé par le biais indexé GPU, mesuré
  meilleur (bancs r4, r7 : prefill Inkling +61 % vs #32883, compute 774 vs
  1051 MiB). Ancienne ligne :
  pr: chunking des requêtes de l'attention Inkling 2 (ggml-org/llama.cpp#32883,
  commit ebc0f114a, 3 commits de sanmai, importés verbatim), posé le
  2026-11-24 sur la base b12670. Premier calque de type « pr » : PR
  amont OUVERTE, non fusionnée, importée sur décision du propriétaire
  (2026-11-24) pour son effet mesuré — banc r3 [bon] : Inkling prod
  1/49 → 49/49 couches GPU, tg 5,10 → 21,86 tok/s, prefill +73 %
  (llama-mix-notes, mesures/2026.md). Build gate : le banc a tourné sur
  un arbre de code identique (461b341e0). RETRAIT : à rejouer au
  prochain cycle tant que la PR est ouverte ; à retirer dès qu'elle
  (ou un équivalent) entre dans la base amont ; à réviser si la PR
  évolue (prototype selon son auteur ; ubatch 1024/2048 suspects dans
  ses propres tests, notre profil prod est en -ub 256).
- RETIRÉ (2026-11-27, base b12801, revert 517cf0345) — condition de RETRAIT atteinte : biais indexé CUDA/HIP de l'amont (ggml-org#33063) et graphe Inkling 2 qui l'utilise (ggml-org#33053), décision du propriétaire. Part avec lui la garde NaN du MMA (ggml-org#32899, encore ouverte) : l'amont ne passe pas par le MMA avec biais indexé, et ses cas de rangée entièrement masquée (mask_row=1) passent (test-backend-ops 22658/22658). Ancienne ligne :
  calque « code adapté » : biais indexé CUDA/HIP de FLASH_ATTN_EXT et graphe
  Inkling 2 qui l'utilise (branche pr/cuda-indexed-bias : GPU retiré de
  ggml-org/llama.cpp#32740 avant merge — commit 9cd195304 inversé, auteur
  pwilkin — + ggml-org/llama.cpp#32899, garde NaN du MMA). Premier calque de
  ce type (accepté par le propriétaire le 2026-11-24). Conflit fattn-tile.cuh
  avec la couche rdna3 résolu à la main : type_K/type_V et
  use_rows/indexed_bias coexistent ; biais indexé et lignes K/V restent sur
  le chemin f16. test-backend-ops complet 21438/21438. NB : l'amont refuse
  le biais indexé côté CPU (ggml-cpu.cpp) — refus levé chez nous, voir le
  calque « code à nous » ci-dessous.
  RETRAIT : dès qu'une PR CUDA/HIP du biais indexé entre dans la base amont.
- pin: CUDA: pack several short rows per block in mul_mat_vec_f (unslothai/llama.cpp#400, commit a5667a9c0) — couche 2, liste A approuvée par mesure (banc r5 : Inkling tg +16,6 % pour l'ensemble des 7 pins).
- RETIRÉ (2026-11-27, base b12801, revert a0f05432b) — remplacé par la fusion SiTU de ggml-org#33060, décision du propriétaire. Ancienne ligne :
  pin: CUDA: fuse the SiTU gate of the MoE experts (unslothai/llama.cpp#402, commit 0bfd204bd) — couche 2, liste A approuvée par mesure (banc r5 : Inkling tg +16,6 % pour l'ensemble des 7 pins).
- RETIRÉ (2026-11-27, base b12801, revert 77832f6a9) — remplacé par la fusion short conv de ggml-org#33060, décision du propriétaire. Ancienne ligne :
  pin: CUDA: fuse the short convolution chain with its state store and residual (unslothai/llama.cpp#411, commit 7e633d60b) — couche 2, liste A approuvée par mesure (banc r5 : Inkling tg +16,6 % pour l'ensemble des 7 pins).
- RETIRÉ (2026-11-27, base b12801, revert b878455a6, avec ses cas de test) — remplacé par la fusion du contrôleur de boucle de ggml-org#33060, décision du propriétaire ; ses fusions en plus (normalisation des poids du routeur, add + rms_norm) partent avec lui, à revoir seulement si le banc le demande. Ancienne ligne :
  pin: CUDA: fuse tanh-mul-add/sub, router weight normalization and add + rms_norm chains (unslothai/llama.cpp#412, commit 874c88cad) — couche 2, liste A approuvée par mesure (banc r5 : Inkling tg +16,6 % pour l'ensemble des 7 pins).
- pin: llama : one MoE cache entry per expert weight for looped layers (unslothai/llama.cpp#421, commit b336a7e65) — couche 2, liste A approuvée par mesure (banc r5 : Inkling tg +16,6 % pour l'ensemble des 7 pins).
- RETIRÉ (2026-11-25, base b12723, revert 80211b438 avec ses cas de test) —
  #32940 n'émet plus le motif à 8 ops ; décision du propriétaire du 2026-11-24.
  Ancienne ligne : pin: CUDA: fuse the row L2 clip chain (unslothai/llama.cpp#401, commit 6c0e84ddf) — couche 2, liste A approuvée par mesure (banc r5 : Inkling tg +16,6 % pour l'ensemble des 7 pins) ; cas de test du pin non repris (conflit tests seul).
- RETIRÉ (2026-11-27, base b12801, revert f0a128d37) — remplacé par la fusion depth mix de ggml-org#33060, décision du propriétaire ; ses cas de test (test_depth_mix_fuse, réintégrés par 52b91bc1a) restent, valides sur le chemin non fusionné. Ancienne ligne :
  pin: CUDA: fuse the depth mix (stack concat, scores, softmax, mix) into one kernel (unslothai/llama.cpp#414, commit f766457c8) — couche 2, liste A approuvée par mesure (banc r5 : Inkling tg +16,6 % pour l'ensemble des 7 pins) ; cas de test du pin non repris (conflit tests seul).
- rdna3: sélection r3, 12 commits (rafasmour/llama.cpp-RDNA3, master, PR du fork
  #47 #61 #71 #73 #75 #77 #81 #85 #87 #94 #96 #98), cherry-pick -x, auteur
  conservé ; #43 (cefeb9b41) vide ici, son changement est déjà présent.
  #61 et #75 sont des ports de PR amont ouvertes (ggml-org #31746, #31761,
  ravel7524). #73 et #98 : cas de test non repris (conflit tests seul).
  #77 corrige l'issue amont #30175 (prefill FA non déterministe sur RDNA3).
  Mesures : banc r6 (Gemma4 tg +12,7 %, prefill +9,8 % ; Qwen3.6 +8,3 % ;
  Inkling +1,7 %) et r8 (ensemble).
  RETIRÉS de cette sélection (2026-11-27, base b12801, décision du propriétaire) :
  47fa88cac (lecture directe des K/V q8_0/q4_0 dans le noyau FA tile, revert
  24fc22af4) et 1d51ca3ef (staging K/V de la tête 256 du noyau tile, revert
  b399584bf) — le chargement du noyau tile a été réécrit par ggml-org#32901 ;
  à reporter sur ce refactor seulement si le banc le justifie (seul Qwen3.6,
  KV q8_0/q4_0, en profitait).
- RETIRÉ (2026-11-27, base b12801, revert b4a3acfdb) — condition de RETRAIT atteinte : l'amont valide FLASH_ATTN_EXT avec biais indexé côté CPU (ggml_validate_flash_attn_ext_indexed_bias) au lieu de le refuser. Ancienne ligne :
  calque « code à nous » (b92222d86, merge 52b91bc1a, approuvé par le
  propriétaire le 2026-11-24) : ggml-cpu accepte FLASH_ATTN_EXT avec biais
  indexé (retrait d'une garde de supports_op ajoutée par
  ggml-org/llama.cpp#32740 ; le noyau CPU de référence est amont). Motif :
  les 24 cas de biais indexé de test-backend-ops étaient sautés faute de
  référence CPU. Banc r11 (Inkling UD-Q4_K_XL, experts en mémoire hôte) :
  aucun effet à l'exécution. RETRAIT : si l'amont lève le refus.
- tests: cas de test de #401, #414, rafasmour #73 et #98 réintégrés
  verbatim (même merge) — les mentions « cas de test non repris » ci-dessus
  sont closes.
- pin: CUDA: add IQ1_M to MMQ (unslothai/llama.cpp#304, commit e4e1eba07) — couche 2, set B : seul pin retenu (approuvé le 2026-11-24 ; #264 et #251 écartés, #405 DSpark mis de côté). Banc r12 : Qwen3.6-35B-A3B UD-IQ1_M prefill +41 % (1388 → 1954 tok/s), tg inchangé ; test-backend-ops 21766/21766 (merge 45d2f8a84).
- calque « code à nous » (merge du 2026-11-25, approuvé par le propriétaire) :
  split-K des GEMM F32 à petite sortie et longue réduction sous HIP, RDNA3
  sauf gfx1100 (4e697a060, cabd9496a, e9a1e1793, 6b17980a4 ; gfx1100 a une table
  SGEMM réglée, exclu jusqu'à mesure) — K découpé en tranches calculées
  par un SGEMM strided batched, puis sommées ; GGML_CUDA_DISABLE_F32_SPLIT_K=1
  le coupe. Cause : la table Tensile SGEMM de rocBLAS pour gfx1101-1103 et
  gfx1150-1153 n'a qu'une solution, sans split-K (rocm-libraries 8faffed0) ;
  ctrl_down d'Inkling 2 sur 2 groupes de travail. Banc r19 : prefill Inkling
  +12,5 % (Q2_K_XL) / +4,7 % (Q4_K_XL), tg et autres modèles inchangés ;
  4 cas test-backend-ops MUL_MAT ajoutés. Brouillon de PR amont :
  llama-mix-notes, banc/notes/pr-amont-split-k-f32-hip.md. RETRAIT : si l'amont
  prend un correctif équivalent, ou si rocBLAS/hipBLASLt choisit bien ces formes
  sur RDNA3 (re-mesurer avec le micro-test banc/microtests/sgemm-splitk.cpp).
- rdna3: lecture directe des K/V quantifiés par le noyau FA tile, portée sur
  le refactor du chargement FA (rafasmour/llama.cpp-RDNA3, commit 47fa88cac,
  porté sur ggml-org#32901 ; ad6d5ab99 sur mix/wip-fattn-tile-qkv). Report
  NON verbatim (le code d'origine ne s'applique plus après #32901) : chargeurs
  quantifiés comme spécialisations de flash_attn_load_tile_impl, routage
  TILE pour ne1 ≤ 8 avec GQA ≥ 2 sur RDNA3_0, têtes 256/512 K == V, sans
  softcap, biais indexé ni lignes K/V. Ajout à nous : chargeur q5_1 et paire
  q8_0/q5_1 (Gemma 4) en plus de q8_0/q8_0, q4_0/q4_0, q8_0/q4_0 ; cas
  test-backend-ops q8_0/q5_1 repris de 2d95e58b1. test-backend-ops complet
  22688/22688 (FLASH_ATTN_EXT 4566/4566).
  Banc r22 (contre mix-b12801-r1) [bon] : Qwen3.6 tg64 +8.2 % à 64k (perte
  r21 reprise), serveur MTP +3.4 % (chevauchant) ; Gemma 4 tg64 +12 à +24 %
  à 32-64k, serveur MTP +7.4 % (plages disjointes) ; prefill neutre. Non
  couverte : q5_1/q4_0 (drafter MTP de Qwen3.6). Conflit mécanique attendu
  avec ggml-org#33178 (renommage indexed_bias → bias_indexed). RETRAIT : si
  l'amont prend une lecture directe des K/V quantifiés dans le noyau tile.
- mix: paire K/V q5_1/q4_0 en lecture directe par le noyau FA tile
  (baeadfa74 sur mix/wip-fattn-tile-q51q40, extension à nous de la couche
  rdna3 47fa88cac portée ci-dessus) : instances dkq256/512 générées,
  prédicat de routage et cas test-backend-ops. Couvre le cache propre du
  drafter MTP de Qwen3.6 (1 couche, tête 256, GQA 8). Le drafter de
  Gemma 4 (gemma4-assistant) n'en profite pas : il partage le KV q8_0/q5_1
  du modèle principal (src/llama-model.cpp:3656), -ctkd/-ctvd y sont
  inertes. Bancs r23-r25d [bon, en profondeur] : Qwen3.6 serveur glouton
  à 52753 tokens tg +3.5 % (plages disjointes 4/4), textes identiques ;
  neutre à 20k (+0.3 %) ; Gemma neutre par construction (r25c +0.1 %),
  le −3 % de r23 était du bruit d'acceptation. Noyau tile 2–4× plus
  rapide que vec sur ces formes (test-backend-ops perf). RETRAIT : avec
  la couche rdna3 ci-dessus.

- amont: réductions de warp HIP par DPP (ggml-org/llama.cpp#32215, commit
  ec3dac264, première build b12839 ; auteur uvos, co-auteurs thelittlefireman,
  Johannes Gäßler), cherry-pick -x verbatim (25c28c024) sur mix/wip-b12839,
  mergé dans mix/gfx1101 (c8171d3f0) après accord du propriétaire le
  2026-11-30 ; tag mix-b12801-r4. Arbre du merge identique octet pour octet
  au candidat mesuré. Mesures (llama-mix-notes, mesures/2026.md, 2026-11-30) :
  décodage +0,5 à +0,8 % (Qwen3.8), prefill inchangé ; 28 noyaux FA tile D=256
  débordent davantage (q8_0/q4_0, q8_0/q5_1, q5_1/q4_0, f16) sans coût mesurable ;
  test-backend-ops 9237/9237 ; dérive KLD 0,0005 à 0,007 = bruit d'ordre de
  sommation (arbre de réduction inversé, voisins d'abord : même valeur qu'un
  changement de -ub seul ; une réduction DPP à ordre conservé est bit à bit
  identique). RETRAIT : au passage de la base à b12839 ou plus (b12864 prévu).

- pr: MMQ J=32 sans débordement sur RDNA3 (ggml-org/llama.cpp#31751, commit
  2dbb0382f, ravel7524 ; PR amont OUVERTE, brouillon), importée verbatim par
  merge --no-ff de la tête de la PR (dae3c1120) sur mix/gfx1101 après accord
  du propriétaire le 2026-11-30 ; tag mix-b12801-r5. Arbre identique octet pour
  octet au candidat mesuré (banc-20261130-pr31751). « #pragma unroll 1 » sur la
  boucle K des noyaux J=32 de disposition Q8_0 (Q4_0, Q5_0, Q8_0, IQ2_XXS,
  IQ3_XXS, IQ3_S, IQ4_NL, IQ4_XS, MXFP4, Q1_0, Q2_0). Mesures (llama-mix-notes,
  mesures/2026.md, 2026-11-30, contre r3 puis r4) : noyaux mul_mat_q débordant
  52 -> 6 ; lots de 17 à 32 jetons +48 à +50 % (Bonsai Q2_0), +23-24 %
  (Qwen3.8) ; pp16/pp48/pp512 inchangés ; KLD 0 bit à bit. RETRAIT : dès que la
  PR (ou un équivalent) entre dans la base amont ; à rejouer à chaque cycle de
  base tant qu'elle est ouverte.

- RETIRÉ (2026-12-04, base b13000, revert ab0b6112f) — condition de RETRAIT atteinte : ggml-org#33504 (111f42974) autorise la fusion short conv quand past est la cellule d'état ; Inkling +2 % à la porte, aucune perte. Ancienne ligne :
  mix: fusion short conv d'Inkling 2 avec les états récurrents lus en place
  (602ad3579, code à nous) — depuis ggml-org#30139 (base b12864), past est lu
  dans la cellule d'état et ggml_cuda_try_fuse_short_conv (amont #33060)
  refusait toujours la fusion (Inkling q2-131k -8,8 % contre r5 ; amont pur
  encore plus lent). Recouvrement accepté seulement quand un fil a toute la
  séquence (décodage) et sans emplacements de retour arrière. Mesures
  (llama-mix-notes, mesures/2026.md, 2026-11-30) : Inkling +3,2 à +3,7 % contre
  r5 ; KLD 0 contre une variante copiant past (lecture en place exacte).
  Touche le code CUDA commun : candidat à proposer à l'amont. RETRAIT : dès que
  l'amont rétablit la fusion.

- pr: lot serveur MTP, trois PR amont ouvertes importées verbatim (cherry-pick
  -x puis merge --no-ff) et intégrées à mix/gfx1101 après accord du
  propriétaire le 2026-11-30 ; tag mix-b12864-r2 :
  ggml-org#33379 (b29ce9b7a : échantillonneur cloné seulement quand le point
  de reprise spéculatif sert, rng non rembobiné au clonage), #32771
  (3a0bc0b11 : pas de jetons de brouillon gardés dans le cache après un arrêt ;
  le déplacement de use_ckpt_tgt de la PR est déjà apporté par #33379),
  #33373 (6842c0b61 : jetons rejoués réacceptés à temp 0). Mesures
  (llama-mix-notes, mesures/2026.md, 2026-11-30) : tokens_cached faux sur 4
  arrêts sur 12 en r1 avec MTP, juste avec le lot ; vitesse et acceptation MTP
  inchangées. RETRAIT : chacune dès qu'elle (ou un équivalent) entre dans la
  base amont ; à rejouer à chaque cycle de base tant qu'elles sont ouvertes.
  #33373 RETIRÉE par la base b12927 (a14280f11, fusionnée le 2026-12-02 ; notre
  import ne différait que d'une ligne de commentaire). #33379 et #32771 restent
  (ouvertes).

- rdna3: points de reprise effacés réutilisés par le serveur (rafasmour/llama.cpp-RDNA3,
  PR du fork #35, 20e260005 par cherry-pick -x -> ba57f9ced, verbatim, 25 lignes
  dans tools/server/server-context.cpp) ; intégré après accord du propriétaire le
  2026-12-01, tag mix-b12864-r3. Mesures (llama-mix-notes, mesures/2026.md,
  2026-11-30 et 2026-12-01, banc/gate-rdna3-pr35.sh) : requête en cache -21 à
  -34 ms sur les 5 préréglages hybrides, création du point de reprise 29-45 ->
  7-11 ms, textes gloutons identiques. #38 du même lot (masque par positions)
  écartée : 0 à +0,7 %. Couche permanente (fork figé, jamais proposée à l'amont) ;
  revalidation après conflit : rejouer banc/gate-rdna3-pr35.sh (sortie identique,
  pas de KLD). RETRAIT : si l'amont réutilise le stockage des points de reprise
  (ou si le propriétaire la propose et qu'elle entre dans la base).

- rdna3: candidats d'échantillonnage bâtis à partir des plus grands logits quand top-k
  suit des échantillonneurs creux (rafasmour/llama.cpp-RDNA3, PR du fork #28,
  d3981f519 par cherry-pick -x -> f8b24e11d, verbatim : common/sampling.cpp,
  sampling.h, test test-sampler-preselect) ; intégré après accord du propriétaire le
  2026-12-01, tag mix-b12864-r4. Mesures (llama-mix-notes, mesures/2026.md,
  2026-12-01, banc/gate-rdna3-pr28.sh, échantillonnage Think des profils, graine
  fixe) : Qwen3.8 +1,4 %, Qwen3.6 MTP +4,0 %, Gemma 4 +2,5 %, Qwen3.8 MTP et Bonsai
  neutres ; textes identiques ; Inkling (top-k 0) non concerné. Couche permanente
  (fork figé) ; revalidation après conflit : test-sampler-preselect + rejouer
  banc/gate-rdna3-pr28.sh (sortie identique, pas de KLD). RETRAIT : si l'amont
  restreint les candidats de top-k de la même façon (ou si la PR proposée entre dans
  la base).

- pr: mémoire par appareil sur /metrics et GET /memory, contexte du brouillon
  compté (ggml-org/llama.cpp#26130, commit 0c27eece8, tobocop2 ; PR amont
  OUVERTE, revue requise), demandée par le propriétaire le 2026-12-05 ; merge
  --no-ff f0f04fe77 de la tête de la PR (3 commits, base b11970) sur
  mix/wip-pr26130, verbatim sauf tools/mtmd/mtmd.cpp : l'assistant
  mtmd_get_ctx_memory_usage() de la PR reprend le calcul actuel de l'amont
  (get_mem_compute() partagé + mem_weights par modèle). Plus
  mix: breakdown d'arrêt du serveur avec le contexte du brouillon (1f2f17c65,
  code à nous, 46 lignes : server_context::print_memory_breakdown() fusionne
  les lignes du brouillon comme get_memory_data() de la PR ; surcharge de
  common_memory_breakdown_print() sur des lignes). Tag banc-20261205-pr26130,
  build recette prod vert. Vérification fonctionnelle (Qwen4 @fit600-cache-kv51,
  llama-mix-notes, 2026-12-05) : breakdown d'arrêt ROCm0 contexte 6449 -> 6557,
  calcul 577 -> 1135, « unaccounted » 1491 -> 824 MiB ; GET /memory et /metrics
  donnent les mêmes octets. Porte allégée (banc/gate-pr26130.sh, 2026-12-05,
  décision du propriétaire : couche serveur seule) [bon] : run-banc glouton
  Inkling / Qwen3.6 / Qwen4 neutre, MTP et textes identiques ; vision Gemma 4
  correcte ; tests serveur test_metrics.py 23/23 (relancés sur le port 18080,
  le 8080 étant pris par un autre service local). Intégrée à mix/gfx1101 par
  avance rapide (98c017e00 -> c6c2738f9) après accord du propriétaire le
  2026-12-05 ; tag mix-b13000-r2, non déployé (prod : mix-b13000-r1).
  RETRAIT : la partie pr dès que #26130 (ou un
  équivalent) entre dans la base ; la partie mix dès que l'amont imprime le
  brouillon à l'arrêt (à proposer avec #26130, décision du propriétaire).

- mix: TOP_K, voie radix — histogrammes réservés après la sortie dans le tampon
  de calcul sur le pool legacy (08f92dde9, code à nous, ggml/src/ggml-cuda/
  top-k.cu, top-k.cuh, ggml-cuda.cu), demandé par le propriétaire le
  2026-12-05. Cause : sur HIP (GGML_HIP_NO_VMM=ON par défaut), le pool legacy
  garde chaque tampon trop petit ; les histogrammes radix du TOP_K de
  l'indexeur QSA de Qwen4 (512 Kio par 4096 cellules KV à ub 512, plafond
  32 Mio) y montaient à ~220 Mio retenus à 192k. Le dispatch passe par
  top_k_select_path() (inchangé) ; get_alloc_size du type de tampon ajoute la
  réserve au TOP_K quand la voie est radix et le pool legacy ;
  GGML_CUDA_TOP_K_RESERVE=0 l'éteint ; sans réserve, avertissement unique et
  retour au pool (même schéma que #23907). Porte (llama-mix-notes,
  2026-12-05, wt/topk) [bon] : test-backend-ops ROCm0 23261/23261, TOP_K
  534/534 réserve active et =0, ARGSORT 101/101 ; long-qwen4-256k.sh (np 1,
  256k, q4_0, cache 4550) : VRAM plate 12064 Mio de 17k à 192k (legacy
  12064 -> 12237), 208 Mio libres à 192k (legacy 35), vitesse inchangée
  (mesure unique, indicatif), tampon de calcul inchangé (la réserve tient sous
  le pic existant). Intégrée à mix/gfx1101 par merge --no-ff après accord du
  propriétaire le 2026-12-05 ; tag mix-b13017-r2 (arbre de code identique à
  08f92dde9), non déployé (prod : mix-b13017-r1). RETRAIT : dès que l'amont
  réserve ces histogrammes ou que le pool VMM marche sur HIP
  (rocm-systems#16036, PR #16014) et devient le défaut ; proposable à l'amont
  (texte du propriétaire).

- pr: tile FlashAttention creux sur RDNA2/3/4, noyau de masque optimisé
  (ggml-org/llama.cpp#32741, commit 64d60c506, IMbackK ; PR amont OUVERTE),
  importée verbatim par merge --no-ff de la tête de la PR (b30a568ea), sans
  conflit textuel ; ggml/src/ggml-cuda/fattn.cu, fattn-common.cuh,
  fattn-tile.cuh, fattn-mma-f16.cuh. Sur gfx1101, avec un cache quantifié, la
  PR ne prend la voie creuse que si ne1 > 2 ou GQA >= 12 et convertit tout le
  cache en F16 : dans ce mix elle ne prend que le prefill (ub 512), le décode
  et la vérification MTP (<= 8 colonnes) restant à la lecture directe des K/V
  quantifiés de la couche rdna3 (ggml_cuda_fattn_tile_direct_kv). Une
  adaptation donnant la priorité au creux au décode (9299e1562) a été mesurée
  plus lente puis retirée (revert 6a3a13fb3) ; elle n'est pas dans l'arbre.
  Mesures sur Qwen4-35B-A3B (QSA, long-256k, q4_0/q4_0) : prefill +18 % à
  115k, jusqu'à +60 % vers 192k ; KLD 0,0214 contre un bruit de 0,0233 (même
  modèle à -ub 256). Porte contre mix-b13017-r2 [bon] : test-backend-ops ROCm0
  23269/23269 ; décode à ±0,3 % sur 5 des 7 préréglages, textes changés sur
  Qwen3.8 et Qwen4 (prefill par le noyau tile, numérique différente) ; Qwen4 en
  échantillonnage de prod, 16 reps par bras : étapes par seconde -0,4 %,
  acceptation MTP -1,6 point (dans le bruit) ; VRAM libre égale. RETRAIT : dès
  que la PR (ou un équivalent) entre dans la base amont ; à rejouer à chaque
  cycle de base tant qu'elle est ouverte.
- mix: cas test-backend-ops FLASH_ATTN_EXT à la forme QSA de Qwen4-35B-A3B
  (334f7cae5, code à nous ; tête 256, GQA 8 et 1, indice creux 2048, 8192 et
  32768 cellules, 1 et 3 colonnes, q4_0/q4_0 et q5_1/q4_0). RETRAIT : avec la
  couche pr ci-dessus.
- mix: journal de chaque croissance du pool legacy CUDA/HIP (4d16b0e64, code à
  nous, ggml-cuda.cu, ggml_cuda_pool_leg::alloc) : une ligne INFO « legacy
  pool[N] +X MiB (request Y MiB), now Z MiB ». Ce pool n'est jamais rendu ni
  compté par --fit ; la ligne permet de suivre ce qu'il retient. RETRAIT : dès
  que le pool VMM marche sur HIP et devient le défaut (rocm-systems#16036).
- mix: scratch FlashAttention réservé derrière dst dans le tampon de calcul
  (caff0cf88, code à nous, fattn-common.cuh, fattn.cu) : get_alloc_size
  interroge launch_fattn à blanc (contexte factice, sans lancement) pour la
  taille de dst_tmp, dst_tmp_meta et KV_max, puis launch_fattn les place à la
  suite de dst au lieu du pool legacy ; GGML_CUDA_FA_SCRATCH_RESERVE=0
  l'éteint. Cause : le prefill creux de #32741 prenait ~50 Mio par contexte
  (principal et brouillon MTP) dans le pool legacy, hors --fit. Mesure
  (Qwen4, long-256k) : projection --fit 11211 -> 11315 Mio, « non compté » à
  l'arrêt 906 -> 802 Mio (celui de r2 : 798), même pic, même vitesse ;
  croissance du pool legacy pendant les tests FA : 0 avec la réserve, 9 sans.
  RETRAIT : dès que l'amont réserve ce scratch ou que le pool VMM marche sur
  HIP et devient le défaut.

- mix: indexeur QSA lisant les clés poolées en place par indices de lignes
  (d91a3dddc, code à nous ; cas de test en mode eval 6af182fbb) : nouvelle op
  ggml_lightning_indexer_rows (ggml.h, ggml.c : src[4] = indices I32 des
  lignes de K), CPU (ops.cpp) et CUDA/HIP (lightning-indexer.cu : les trois
  noyaux lisent K[rows[i]]) ; les autres backends la refusent. qwen4exp
  passe les clés poolées du cache quantifié (kpool_access::pooled_rows, vue
  sans copie) et les indices pool_cells, au lieu d'un get_rows en F32 de
  toutes les clés poolées à chaque jeton. Cas test-backend-ops
  LIGHTNING_INDEXER à indices (F16/Q4_0/Q5_1/Q8_0 × 1/3/7/512 jetons),
  23285/23285. Mesures sur Qwen4-35B-A3B (long-256k, q4_0/q4_0, une passe par
  bras, indicatif) : KLD 0,0062 contre un bruit de 0,0231 ; décode +0,9 % à
  17k, +2,4 % à 115k, +3,3 % vers 192k, textes identiques ; tampons de calcul
  -128 Mio (projection --fit 11315 -> 11188 Mio, pic 12170 -> 12042) ; au
  profil à 131k, k_get_rows 1,01 -> 0,03 ms/jeton, indexeur 0,24 -> 0,42,
  GPU par jeton -4,3 %. RETRAIT : dès que l'amont lit les clés de l'indexeur
  en place ; proposable à l'amont (texte du propriétaire).

- mix: FA tile creux lisant le cache K/V quantifié en place pour les petits lots
  (0a2b737d9, code à nous, fattn-common.cuh, fattn-tile.cuh) : variante creuse
  du chargeur quantifié (lignes prises dans la liste d'indices, comme les
  chargeurs F16 creux) et lancement creux permis quand K et V sont tous deux
  lus en quantifié (ggml_cuda_fattn_tile_direct_kv : RDNA3, tête 256/512,
  <= 8 colonnes). Le décode et la vérification MTP de Qwen4-35B-A3B (QSA,
  indice creux 2048) ne lisent plus que les positions choisies au lieu de tout
  le cache ; le prefill garde le creux converti en F16 de #32741.
  GGML_CUDA_FA_SPARSE_DIRECT=0 revient à la lecture directe dense. Mesures sur
  Qwen4 (q4_0/q4_0) : KLD à -ub 8 0,0223 contre un bruit de 0,0219 ;
  long-256k, une passe par bras : tg +6 % à 17k, +24 % à 115k, +44 % vers
  192k (45-46 t/s de 115k à 192k), prefill et VRAM inchangés ; profil à 131k :
  FA de décode 3,89 -> 0,42 ms/jeton, GPU par jeton -20 %. Porte contre
  mix-b13017-r4 [bon] : test-backend-ops ROCm0 23285/23285 ; 6 préréglages
  sans indice creux à ±0,2 % ; Qwen4 en échantillonnage de prod, 16 reps par
  bras, étapes par seconde +3,3 % à 17k. RETRAIT : dès que l'amont lit les K/V
  quantifiés dans le noyau tile creux ; proposable à l'amont avec la couche
  rdna3 de lecture directe (texte du propriétaire).

- mix: garde __trap autour de l'include hipCUB de l'ARGSORT (f2822bd44, code à
  nous, argsort.cu, complément de la couche af678a5a8) : vendors/hip.h définit
  __trap() en macro ; sous ROCm 10.3, hipCUB inclut libhipcxx, qui déclare sa
  propre fonction __trap(), et la macro la réécrit (erreur de compilation).
  push_macro / undef / pop_macro autour de l'include : sans effet sous 10.2.
  Porte : build vert sous 10.2.0 et 10.3.0rc0 ; sous 10.2.0, textes glouton
  identiques à ceux de mix-b13045-r1 (Qwen4, Inkling) ; arbre de code de la
  fusion identique à f2822bd44. Le build sous 10.3 demande en plus
  include/hipccl dans le chemin d'inclusion HIP (libhipcxx), hors de ce dépôt
  pour l'instant. RETRAIT : avec la couche af678a5a8, ou si vendors/hip.h
  cesse de définir __trap en macro.

## Conflits

Néant en cours.

- TRANCHÉ le 2026-11-25 par le propriétaire — fusion RMS_NORM + MUL + RoPE
  multi-sections : l'amont ggml-org#32500 (base b12723) l'emporte sur le
  commit rdna3 22275994b (rafasmour, même fusion pour MROPE/IMROPE). Au merge
  de b12723 : rope.cu et l'aiguillage de ggml-cuda.cu pris de l'amont, cas de
  test de 22275994b retirés. #32500 n'a pas été testée sous ROCm par son
  auteur : banc Qwen3.6 contre r4 au build gate.
- Compatibles, conservés tous deux (merge b12723) : rdna3 ee09feff8 (lecture
  en place des états récurrents) et ggml-org#31669 (rejeu GDN). Le rejeu
  suppose n_rs_seq > 0, cas où is_s_copy_identity() renvoie déjà faux.

- TRANCHÉ le 2026-11-24 par le propriétaire — biais relatif FA : la
  lignée native (upstream #32740, biais indexé sur FLASH_ATTN_EXT, déjà
  dans la base b12670) l'emporte ; les pins unsloth du biais relatif
  (#385 chunking, #386 FLASH_ATTN_EXT_BANDED, #413 lecture du biais
  dans le kernel vec) sont EXCLUS de la couche 2. Motifs : #386 étend
  l'op banded de l'Inkling 1 de juillet (ggml-org#25731, ouvert depuis
  le 2026-07-15, op absent de l'amont) — voie parallèle au design
  retenu par l'amont ; #385 redondant avec ggml-org#32883 (même idée,
  plus général) ; #413 inopérant en prod (K/V q5_0 ; utile seulement
  en f16, et sans objet une fois le biais indexé adopté). La couche 2
  peut prendre d'autres pins unsloth, hors biais relatif. Détails :
  llama-mix-notes, banc/notes/inkling-fast-validation-externe-2026-11-24.md.

## Défauts connus

- (aucun)
- LEVÉ le 2026-11-24 — mix-b12670-r1 (`e9207edb3`), « arrêt
  silencieux : breakdown jamais imprimé côté candidat » : artefact de
  harnais, pas un défaut du mix. run-banc.sh tuait le serveur sans
  l'attendre ; l'orphelin était coupé en plein teardown (log async).
  Avec le trap corrigé (wait + exit consigné), banc r2 du 2026-11-24 :
  exit=0 et breakdown imprimé des deux côtés. Côté notes :
  mesures/2026.md (ligne 2026-11-24).

## Limitations connues

- UI web désactivée au build (`-DLLAMA_USE_PREBUILT_UI=OFF`) :
  le resolver de version a saisi le numéro b12325, venu du fetch du
  fork rdna3 (tag inexistant sur ggml-org) — le dist HF « apparié »
  à ce numéro ne peut pas exister, et le fallback `latest` apporte
  un layout SvelteKit incompatible avec la validation de b12292
  (vérifié : b12292 lui-même n'est plus servi non plus, 404).
  Recovery manuel si réactivé : `rm -rf build/tools/ui`, puis
  reconfigure avec le drapeau.
- Serveur headless attendu : avertissement CMake « no assets
  available » normal, pas une erreur.

## Dérogations (autorisées par le propriétaire)

- 2026-11-24 — réécriture d'historique de mix/gfx1101, malgré « pas de
  re-création d'historique » : courriel d'auteur erroné sur les 15
  commits du propriétaire (faute de user.email local). Auteur et
  committer seuls changés, arbres identiques octet pour octet ; les
  30 commits rafasmour et la base amont sont inchangés ; tag
  mix-b12670-r1 recréé sur le nouveau SHA (e9207edb3), push forcé avec
  bail. Table ancien → nouveau SHA : llama-mix-notes,
  banc/notes/remappage-sha-2026-11-24.md.
