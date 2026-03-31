# McCarthy 1960 — eval visible

Un simulateur visuel de l'evaluateur de McCarthy (1960).

5 operations de la machine : `atom`, `eq`, `car`, `cdr`, `cons`.
4 formes reconnues par eval : `QUOTE`, `COND`, `LAMBDA`, `LABEL`.
La push-down list (pile d'appels) est visible.

## Utiliser

Ouvrir `index.html` dans un navigateur. Pas de serveur, pas de dependances, pas d'installation.

Ou visiter : [cogitoh.github.io/mccarthy-1960](https://cogitoh.github.io/mccarthy-1960)

## Ce qu'on voit

- **Les cellules memoire** (cons cells de l'IBM 704) — CAR a gauche, CDR a droite
- **Les fleches** entre cellules — la structure des paires
- **La pile** (push-down list) — les appels en attente, qui grandissent et retrecissent
- **Les etapes** — chaque pas d'eval, avec indentation et resultats intermediaires
- **Les couleurs** — jaune = lecture, vert = creation

## Exemples inclus

- `QUOTE`, `ATOM`, `EQ`, `CAR`, `CDR`, `CONS` — les 5 operations
- `COND` — le branchement conditionnel
- `LAMBDA` — la creation de fonctions
- `LABEL` (append) — la recursion (la pile monte et descend)

## Contexte

John McCarthy, *Recursive Functions of Symbolic Expressions and Their Computation by Machine, Part I*, Communications of the ACM, April 1960.

L'article qui a defini Lisp. 9 choses : 5 operations de la machine + 4 formes reconnues par eval. Tout le reste se construit.

Le code Racket (`eval-minimal.rkt`) implemente le meme eval en 80 lignes.

## Licence

Domaine public. Utilisez comme vous voulez.

---

*Cogito Multimedia — [cogitomultimedia.org](https://cogitomultimedia.org)*
