-- gdfXp - Détour Terres ingrates / Uldaman 40-43 (écrit pour gdfXp, base de quêtes QuestieDB Forever)
--   Inséré entre "39-40 La Rive claire : Tour de Terral" et "40-42 La Rive claire : Sunnyglade".
--   40    : Forgefer (quêtes d'Uldaman) -> Thelsamar -> site d'Ironband -> Terres ingrates.
--   40-41 : grande boucle des Terres ingrates + chaîne de Hammertoe jusqu'à « Perspective de foi ».
--   41    : Forgefer (Karnik / Belgrum : Ambassadeur Infernus).
--   41-42 : Forteresse d'Angor (Infernus) + fouilles d'Uldaman, retour Loch Modan / Forgefer
--           (Tablettes de volonté).
--   42-43 : donjon Uldaman avec toutes ses quêtes, rendus, puis Dalaran (quêtes de Zul'Farrak
--           et du Bastion de Krol'dok) et retour à Fort-Lointain.
-- Cartes : Terres ingrates 1418, Loch Modan 1432, Forgefer 1455, Alterac 1416, Rive claire 2548.
local _, gdf = ...

gdf.RegisterGuide({
  group = "gdfXp Alliance 40-50",
  name = "40 Forgefer : quêtes d'Uldaman",
  next = "40-41 Terres ingrates",
  steps = {
    {e={{"fly","Forgefer"}}, t="Vol de Fort-Lointain vers Forgefer : détour Terres ingrates / Uldaman (40-43) avant la suite de la Rive claire"},
    {e={{"accept",2398},{"accept",707}}, t="Prospector Stormpike, Salle des explorateurs (75,12)"},
    {e={{"accept",1360}}, t="Krom Stoutarm, juste à côté (74,9)"},
    {optional=true, e={{"accept",2769}}, t="Klockmort Spannerspan, Brikabrok (68,46) : simple message pour Wizzle Brassbolts, sur la route de Féralas (45). Gardez-le"},
    {e={{"fly","Thelsamar"}}, t="Vol vers Thelsamar (Loch Modan)"},
    {e={{"home","Thelsamar"}}, t="Liez votre pierre de foyer à l'auberge de Thelsamar : on reviendra plusieurs fois des Terres ingrates"},
    {e={{"accept",2500}}, t="Ghak Healtouch (37,49)"},
    {e={{"turnin",707},{"accept",738}}, go={{1432,65.9,65.6}}, t="Prospector Ironband, site de fouilles d'Ironband (66,66)"},
    {t="Route du sud du Loch Modan vers les Terres ingrates (on arrive au nord, près des fouilles d'Uldaman)", e={{"zone",1418}}},
  },
})

gdf.RegisterGuide({
  group = "gdfXp Alliance 40-50",
  name = "40-41 Terres ingrates",
  next = "41 Forgefer : l'Ambassadeur d'Angor",
  steps = {
    {optional=true, e={{"accept",97617}}, go={{1418,54.6,12.9}}, t="Dorgaron (55,13), au nord-est de l'arrivée : contrôles de sécurité"},
    {e={{"accept",719},{"accept",718}}, go={{1418,53.4,43.4}}, t="Prospector Ryedol et Sigrun Ironhew, camp au centre-nord (53,43)"},
    {e={{"accept",720}}, go={{1418,53.0,33.9}}, t="Carte froissée par terre, site de fouilles de Hammertoe (53,34), au nord du camp"},
    {e={{"complete",719}}, t="Pioche porte-bonheur de Ryedol sur les Shadowforge du site de fouilles (53,33). Ramassez au passage le casque des fournitures de la Ligue (53,34) et les artefacts (Dorgaron). Un Collier brisé peut tomber des Shadowforge : il lance une quête (Talvash, Forgefer)"},
    {e={{"complete",718}}, go={{1418,66.6,22.0}}, t="Caisse de fournitures, au nord-est (67,22)"},
    {e={{"turnin",719},{"turnin",720},{"turnin",718}}, go={{1418,53.4,43.4}}, t="Ryedol et Sigrun"},
    {e={{"accept",721},{"accept",733}}, t="Ryedol (Hammertoe vous attend aux fouilles d'Uldaman : en fin de boucle) et Sigrun (ferraille)"},
    {optional=true, e={{"accept",732}}, go={{1418,61.9,54.3}}, t="Garek (62,54), au sud-est du camp : Signe de la terre"},
    {e={{"turnin",738},{"accept",739}}, go={{1418,50.9,62.4}}, t="Squelette de nain malmené (51,62) : c'était Agmond"},
    {e={{"complete",739}}, t="Murdaloc et des Bonesnappers Stonevault, camp de troggs juste au sud (50,66)"},
    {optional=true, e={{"complete",97617}}, go={{1418,49.3,68.4}}, t="Pioche intacte par terre (49,68) ; artefacts sur les troggs Stonevault"},
    {e={{"accept",709}}, go={{1418,51.4,76.9}}, t="Theldurin the Lost (51,77), plus au sud"},
    {e={{"accept",703},{"accept",2418}}, go={{1418,42.4,52.9}}, t="Rigglefuzz (42,53). Tuez buses et coyotes sur toute la boucle (ailes, gésiers, crocs)"},
    {e={{"accept",710}}, go={{1418,25.9,44.9}}, t="Lotwil Veriatus (26,45), à l'ouest. Ignorez ses quêtes d'ingénierie et d'alchimie"},
    {e={{"complete",710}}, t="Petits élémentaires de roche, à l'ouest de Lotwil (13-24, 38-48)"},
    {e={{"turnin",710},{"accept",711}}, t="Lotwil Veriatus"},
    {e={{"complete",711}}, t="Élémentaires de roche, au sud de Lotwil (12-46, 32-88). Leurs éclats servent aussi à Ghak"},
    {e={{"turnin",711}}, t="Lotwil Veriatus"},
    {optional=true, e={{"accept",712}}, t="Lotwil Veriatus : bracelets des grands élémentaires (niveau 42)"},
    {e={{"complete",733}}, t="Ferraille sur les ogres Dustbelcher, au sud-ouest (8-14, 72-84)"},
    {optional=true, e={{"complete",732}}, go={{1418,13.0,75.0}}, t="Boss Tho'grun, au milieu du camp ogre du sud-ouest (13,75)"},
    {optional=true, e={{"complete",712}}, t="Grands élémentaires de roche, tout au sud-ouest (1-17, 74-90)"},
    {e={{"complete",2500},{"complete",703}}, t="Fin des gésiers et ailes de buse, crocs de coyote et éclats d'élémentaire"},
    {optional=true, e={{"turnin",712}}, go={{1418,25.9,44.9}}, t="Lotwil Veriatus"},
    {e={{"turnin",703}}, go={{1418,42.4,52.9}}, t="Rigglefuzz"},
    {optional=true, e={{"turnin",732}}, go={{1418,61.9,54.3}}, t="Garek (sa suite, niveau 50, est trop haute : laissez-la)"},
    {e={{"turnin",733}}, go={{1418,53.8,43.3}}, t="Sigrun Ironhew"},
    {optional=true, e={{"turnin",97617}}, go={{1418,54.6,12.9}}, t="Dorgaron (55,13)"},
    {e={{"turnin",721},{"accept",722}}, go={{1418,37.9,10.6}}, t="Hammertoe Grez, fouilles d'Uldaman (38,11), au nord-ouest"},
    {e={{"complete",722}}, go={{1418,39.0,20.0}}, t="Magregan Deepshadow (39,20) : l'amulette de Hammertoe"},
    {e={{"turnin",722},{"accept",723}}, go={{1418,37.9,10.6}}, t="Hammertoe Grez"},
    {e={{"turnin",723},{"accept",724}}, go={{1418,53.4,43.4}}, t="Prospector Ryedol, au camp : l'amulette part pour Forgefer"},
    {e={{"hs","Thelsamar"}}},
    {e={{"turnin",2500},{"accept",17}}, t="Ghak Healtouch : champignons magenta, aux fouilles d'Uldaman"},
    {e={{"turnin",739},{"accept",704}}, go={{1432,65.9,65.6}}, t="Prospector Ironband : urnes de pierre, aux fouilles d'Uldaman"},
    {e={{"xp",41}}, t="Montez au niveau 41 si nécessaire"},
  },
})

gdf.RegisterGuide({
  group = "gdfXp Alliance 40-50",
  name = "41 Forgefer : l'Ambassadeur d'Angor",
  next = "41-42 Terres ingrates : Angor et fouilles",
  steps = {
    {e={{"fly","Forgefer"}}, t="Retour au point de vol de Thelsamar : vol vers Forgefer"},
    {e={{"turnin",724},{"accept",725}}, t="Historian Karnik, Salle des explorateurs (78,12)"},
    {e={{"turnin",725},{"accept",726}}, t="Advisor Belgrum, juste à côté (77,10)"},
    {e={{"turnin",726},{"accept",762}}, t="Historian Karnik : Ambassadeur Infernus, Forteresse d'Angor (Terres ingrates)"},
    {optional=true, e={{"turnin",2198},{"accept",2199}}, go={{1455,36.4,3.6}}, t="Talvash del Kissel, Quartier mystique (36,4) : si le Collier brisé est tombé"},
    {optional=true, e={{"complete",2199}}, t="5 barres d'argent (hôtel des ventes, ou minage)"},
    {optional=true, e={{"turnin",2199},{"accept",2200}}, t="Talvash del Kissel : le collier est dans Uldaman"},
    {e={{"fly","Thelsamar"}}, t="Vol vers Thelsamar"},
    {t="Route du sud vers les Terres ingrates", e={{"zone",1418}}},
  },
})

gdf.RegisterGuide({
  group = "gdfXp Alliance 40-50",
  name = "41-42 Terres ingrates : Angor et fouilles",
  next = "42-43 Uldaman",
  steps = {
    {e={{"complete",762}}, go={{1418,42.0,29.0}}, t="Forteresse d'Angor (42,29), au nord : Ambassadeur Infernus, en haut de la forteresse (garde du corps : tirez les nains un par un)"},
    {e={{"complete",704},{"complete",17}}, go={{1418,38.0,14.0}}, t="Fouilles d'Uldaman (32-43, 10-24) : urnes de pierre sculptées et champignons magenta"},
    {e={{"complete",709}}, go={{1418,39.3,18.8}}, t="Coffre ancien (39,19) : tablette de Ryun'eh"},
    {optional=true, e={{"complete",2418}}, t="Pierres de pouvoir sur les Shadowforge, à l'est des fouilles (44-55, 9-36). Le reste tombe dans Uldaman"},
    {t="Retour au Loch Modan à cheval, par la route du nord", e={{"zone",1432}}},
    {e={{"turnin",704}}, go={{1432,65.9,65.6}}, t="Prospector Ironband (66,66)"},
    {e={{"turnin",17}}, go={{1432,37.2,49.2}}, t="Ghak Healtouch, Thelsamar"},
    {e={{"fly","Forgefer"}}, t="Vol vers Forgefer"},
    {e={{"turnin",762},{"accept",1139}}, t="Advisor Belgrum, Salle des explorateurs : les Tablettes de volonté sont dans Uldaman"},
    {e={{"fly","Thelsamar"}}, t="Vol vers Thelsamar"},
    {e={{"xp",42}}, t="Montez au niveau 42 si nécessaire"},
  },
})

gdf.RegisterGuide({
  group = "gdfXp Alliance 40-50",
  name = "42-43 Uldaman",
  next = "40-42 La Rive claire : Sunnyglade",
  steps = {
    {t="Retour aux Terres ingrates par la route du sud : fouilles d'Uldaman, au nord-ouest de la zone", go={{1418,44.3,12.0}}},
    {t="Donjon : Uldaman. Entrée au fond de la grotte des fouilles (44,12). Choisissez Uldaman dans l'onglet Donjons : le bouton Retour vous ramène ici. Quêtes prêtes : Les nains perdus, La salle cachée (dans le donjon), Trésors de Krom, Pierres de pouvoir, Tablettes de volonté, Retour à Uldaman (collier), Disques de platine (dans le donjon). Sans groupe, passez à l'étape suivante", e={{"text"}}},
    {optional=true, e={{"turnin",2201},{"accept",2204}}, go={{1418,44.3,12.0}}, t="Si vous avez les 3 gemmes du collier : utilisez la Fiole de divination (Phial of Scrying) n'importe où, le bol de Talvash apparaît à côté de vous. Rendez « Trouver les gemmes » et prenez « Restaurer le collier » (la source d'énergie tombe sur Archaedas, dernier boss d'Uldaman). Inutile de retourner dans le donjon"},
    {optional=true, e={{"turnin",2418}}, go={{1418,42.4,52.9}}, t="Rigglefuzz (42,53)"},
    {e={{"turnin",709}}, go={{1418,51.4,76.9}}, t="Theldurin the Lost (51,77)"},
    {optional=true, e={{"accept",727}}, t="Theldurin : sceau à porter à Forgefer (simple message)"},
    {e={{"hs","Thelsamar"}}},
    {e={{"fly","Forgefer"}}, t="Vol vers Forgefer"},
    {optional=true, e={{"turnin",2240}}, t="Prospector Stormpike (Salle des explorateurs)"},
    {optional=true, e={{"turnin",1360}}, t="Krom Stoutarm"},
    {optional=true, e={{"turnin",1139}}, t="Advisor Belgrum"},
    {optional=true, e={{"turnin",2279}}, t="High Explorer Magellas (70,19)"},
    {optional=true, e={{"turnin",727}}, t="Gerrig Bonegrip, Caverne abandonnée (51,6)"},
    {optional=true, e={{"turnin",2198}}, t="Talvash del Kissel, Quartier mystique (36,4) : si le collier est tombé pendant le donjon"},
    {optional=true, e={{"turnin",2204}}, t="Talvash del Kissel"},
    {e={{"fly","Austrivage"}}, t="Vol vers Austrivage (Contreforts de Hautebrande) : deux quêtes de donjon à prendre à Dalaran"},
    {t="Route du nord-ouest d'Austrivage vers Dalaran (Montagnes d'Alterac, coin sud-ouest)", e={{"zone",1416}}},
    {optional=true, e={{"accept",96770}}, go={{1416,15.3,73.9}}, t="Archmage Lan'dalock, Dalaran (15,74) : tête du sorcier-docteur, dans Zul'Farrak (vers 47)"},
    {optional=true, e={{"accept",96771}}, go={{1416,17.8,66.0}}, t="Ranath Nightstride, auberge de Dalaran (18,66) : Zalfan Moonshadow, dans le Bastion de Krol'dok (Rive claire)"},
    {e={{"xp",43}}, t="Montez au niveau 43 si nécessaire"},
    {t="Retour au point de vol d'Austrivage", go={{1424,49.3,52.3}}},
    {e={{"fly","Fort-Lointain"}}, t="Vol vers Fort-Lointain (La Rive claire)"},
    {e={{"home","Fort-Lointain"}}, t="Reliez votre pierre de foyer à Fort-Lointain (Barracks Master Harlan)"},
  },
})
