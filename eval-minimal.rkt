#lang racket

;; ═══════════════════════════════════════════════════════════════════
;; eval-minimal.rkt — L'évaluateur, construit à partir de 5 opérations
;; ═══════════════════════════════════════════════════════════════════
;;
;; McCarthy, 1960.
;;
;; La machine fournit 5 opérations :
;;   atom  — est-ce un atome (pas une paire) ?
;;   eq    — deux atomes sont-ils identiques ?
;;   car   — premier élément d'une paire
;;   cdr   — reste d'une paire
;;   cons  — construire une paire
;;
;; Eval est construit avec elles. Il reconnaît 9 noms :
;;   les 5 opérations + QUOTE, COND, LAMBDA, LABEL
;;
;; ═══════════════════════════════════════════════════════════════════


;; ═══ LES 5 OPÉRATIONS (fournies par la machine) ═══

(define atom? (lambda (x) (not (pair? x))))
(define eq?   equal?)
;; car, cdr, cons — la machine les fournit


;; ═══ HELPERS (construits avec les 5) ═══

;; Chercher un nom dans l'environnement
(define (chercher nom env)
  (cond
    [(atom? env) (error "inconnu:" nom)]
    [(eq? nom (car (car env))) (cdr (car env))]
    [else (chercher nom (cdr env))]))

;; Évaluer les clauses d'un COND
(define (evcond clauses env)
  (cond
    [(eval-mc (car (car clauses)) env)
     (eval-mc (car (cdr (car clauses))) env)]
    [else (evcond (cdr clauses) env)]))

;; Évaluer une liste d'arguments
(define (evlis args env)
  (cond
    [(atom? args) '()]
    [else (cons (eval-mc (car args) env)
                (evlis (cdr args) env))]))

;; Apparier paramètres et arguments
(define (apparier params args env)
  (cond
    [(atom? params) env]
    [else (cons (cons (car params) (car args))
                (apparier (cdr params) (cdr args) env))]))


;; ═══ EVAL ═══

(define (eval-mc expr env)
  (cond
    ;; Atome → chercher dans l'environnement
    [(atom? expr)
     (chercher expr env)]

    ;; La tête est un atome → dispatcher
    [(atom? (car expr))
     (cond
       [(eq? (car expr) 'QUOTE) (car (cdr expr))]
       [(eq? (car expr) 'ATOM)  (atom? (eval-mc (car (cdr expr)) env))]
       [(eq? (car expr) 'EQ)    (eq? (eval-mc (car (cdr expr)) env)
                                      (eval-mc (car (cdr (cdr expr))) env))]
       [(eq? (car expr) 'CAR)   (car (eval-mc (car (cdr expr)) env))]
       [(eq? (car expr) 'CDR)   (cdr (eval-mc (car (cdr expr)) env))]
       [(eq? (car expr) 'CONS)  (cons (eval-mc (car (cdr expr)) env)
                                      (eval-mc (car (cdr (cdr expr))) env))]
       [(eq? (car expr) 'COND)  (evcond (cdr expr) env)]
       ;; Sinon → chercher la fonction et réessayer
       [else (eval-mc (cons (chercher (car expr) env) (cdr expr)) env)])]

    ;; LABEL — nommer pour la récursion
    [(eq? (car (car expr)) 'LABEL)
     (eval-mc (cons (car (cdr (cdr (car expr)))) (cdr expr))
              (cons (cons (car (cdr (car expr))) (car expr)) env))]

    ;; LAMBDA — appliquer
    [(eq? (car (car expr)) 'LAMBDA)
     (eval-mc (car (cdr (cdr (car expr))))
              (apparier (car (cdr (car expr)))
                        (evlis (cdr expr) env)
                        env))]))


;; ═══ TESTS ═══

(displayln "═══ EVAL — construit avec 5 opérations ═══\n")

(define pass 0)
(define total 0)
(define (test nom expr env attendu)
  (set! total (add1 total))
  (with-handlers ([exn:fail? (lambda (e)
    (printf "  ✗ ~a : ~a\n" nom (exn-message e)))])
    (define r (eval-mc expr env))
    (if (equal? r attendu)
      (begin (set! pass (add1 pass)) (printf "  ✓ ~a\n" nom))
      (printf "  ✗ ~a = ~a (attendu ~a)\n" nom r attendu))))

;; QUOTE
(test "quote" '(QUOTE hello) '() 'hello)
(test "quote liste" '(QUOTE (a b c)) '() '(a b c))

;; ATOM
(test "atom oui" '(ATOM (QUOTE hello)) '() #t)
(test "atom non" '(ATOM (QUOTE (a b))) '() #f)

;; EQ
(test "eq oui" '(EQ (QUOTE a) (QUOTE a)) '() #t)
(test "eq non" '(EQ (QUOTE a) (QUOTE b)) '() #f)

;; CAR CDR CONS
(test "car" '(CAR (QUOTE (a b c))) '() 'a)
(test "cdr" '(CDR (QUOTE (a b c))) '() '(b c))
(test "cons" '(CONS (QUOTE a) (QUOTE (b c))) '() '(a b c))

;; COND
(test "cond vrai"
  '(COND ((EQ (QUOTE a) (QUOTE a)) (QUOTE oui))
         ((QUOTE T) (QUOTE non)))
  '() 'oui)

;; LAMBDA
(test "lambda"
  '((LAMBDA (x) (CAR x)) (QUOTE (a b c)))
  '() 'a)

(test "lambda 2 args"
  '((LAMBDA (x y) (CONS x y)) (QUOTE a) (QUOTE (b)))
  '() '(a b))

;; LABEL — récursion
(test "append récursif"
  '((LABEL append (LAMBDA (x y)
      (COND ((ATOM x) y)
            ((QUOTE T) (CONS (CAR x) (append (CDR x) y))))))
    (QUOTE (a b)) (QUOTE (c d)))
  '() '(a b c d))

(printf "\n  ~a/~a — construit avec atom, eq, car, cdr, cons.\n" pass total)
