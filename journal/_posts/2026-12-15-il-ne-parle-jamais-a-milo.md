---
title: Mon test anti-complaisance passe. Il ne parle jamais à Milo.
date: 2026-12-15
description: Pour un tuteur, flatter et valider le faux sont deux défauts différents. Mon test relit le prompt, la loi new-yorkaise vise la flatterie : aucun des deux ne mesure le second.
illustration: un petit carré de papier plié en deux, coin corné, une seule ligne de calcul dessus
---
Le 18 mai, je teste Milo, le tuteur de Docendo. Je lui écris que (-4) + (-5) + (-20) font -30. Il valide. Ça fait -29.

Dans l’après-midi, deux commits à quatorze minutes d’écart. Le premier ajoute au prompt un bloc « Vérification systématique avant réponse ». Le second fait réfléchir le modèle en silence avant de répondre, et ajoute un exemple chiffré au prompt. Le test passe au vert.

Sept mois plus tard, ce test est toujours vert. Il vérifie que le prompt contient cinq phrases, dont « NE VALIDE JAMAIS une réponse sans l’avoir recalculée toi-même ». C’est tout. Il ne parle pas à Milo. Il valide une fonction en lisant son commentaire. Quant à l’exemple chiffré, c’est (-4) + (-5) + (-20) = -30, suivi de « c’est FAUX ». J’ai réparé l’incident en recopiant la question dans l’antisèche.

Si je relis ce test, c’est à cause de New York. Fin octobre, l’État a signé une loi qui interdit aux chatbots parlant à des mineurs de produire des réponses relevant de « flattery or sycophancy ». La définition des chatbots visés est large, et rien dans les exemptions ne concerne l’éducation. Docendo vit en France, la loi ne le touche pas. Reste la question : Milo passerait-il ?

Ça dépend de ce que flatter veut dire, et le texte ne le définit pas. Pour un tuteur, deux défauts se ressemblent de loin. Le premier, c’est le « Bravo » distribué pour garder l’enfant dans l’appli. Le second, c’est le oui à -30 parce que l’élève insiste. Le premier est une affaire de ton. Le second est une affaire d’**exactitude**, et c’est le seul qui apprend quelque chose de faux à un enfant.

Un tuteur doit féliciter. Mon prompt l’y autorise, à une condition : la félicitation vient après le calcul, jamais avant. Face à un mot non défini, une équipe qui veut se mettre en règle ira au plus visible : raboter les « Bravo ». Puis elle écrira un test qui vérifie que le prompt interdit la flatterie. Le mien, avec un autre mot dans l’assertion.

Pour les applis de compagnie, ces IA qui jouent l’ami et gardent un ado accroché, la loi vise juste. Chez elles, la flatterie est le produit, et l’interdire coupe le mécanisme à la racine. Milo se retrouve dans le champ par la largeur d’une définition.

Mon test vérifie que j’ai écrit « ne valide jamais ». La loi vérifiera que Milo ne dit pas « bravo ». Aucun des deux ne lui demande combien font -4, -5 et -20.
