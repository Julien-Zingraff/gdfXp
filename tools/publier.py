"""Copie l'addon de travail vers ce depot git (version publique).

Usage : python -I tools/publier.py "<dossier de travail gdfXp>"

Guides/40_Donjons.lua est genere depuis ForeverDungeonJournal, qui n'a pas de licence :
la version publique n'en garde que les faits (quetes, niveaux, PNJ, lieux, coordonnees)
et retire ses textes (indications d'entree, notes, resumes d'objectifs).
"""
import os, re, shutil, sys

SRC = os.path.abspath(sys.argv[1])
DST = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GARDER = re.compile(r'^(Où|Rendre|Niveau|Fin du donjon)')
TEXTE = re.compile(r'(,\s*)?t="((?:[^"\\]|\\.)*)"')


def nettoyer(ligne):
    def sub(m):
        virgule, t = m[1] or '', m[2]
        if t.startswith('Entrée du donjon'):
            return virgule + 't="Entrée du donjon"'
        if t.startswith('Quête démarrée par un objet'):
            return virgule + 't="Quête démarrée par un objet"'
        if GARDER.match(t):
            return m[0]
        # note retiree ; une etape sans quete garde un texte vide
        return '' if 'e={{' in ligne else virgule + 't=""'
    return TEXTE.sub(sub, ligne)


def main():
    for racine, dossiers, fichiers in os.walk(SRC):
        dossiers[:] = [d for d in dossiers if d not in ('__pycache__', '.git')]
        for f in fichiers:
            if f.endswith(('.json', '.zip', '.pyc')):
                continue
            src = os.path.join(racine, f)
            rel = os.path.relpath(src, SRC).replace(os.sep, '/')
            dst = os.path.join(DST, rel)
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            if rel == 'Guides/40_Donjons.lua':
                lignes = open(src, encoding='utf-8').read().splitlines(keepends=True)
                open(dst, 'w', encoding='utf-8', newline='').write(''.join(nettoyer(l) for l in lignes))
            else:
                shutil.copy2(src, dst)
            print(rel)


main()
