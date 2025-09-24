;; Community Garden Harvest Distribution Contract
;; This contract manages the fair distribution of digital harvest tokens to community gardeners

;; Define SIP-010 Fungible Token trait
(define-trait harvest-token-trait
    (
        (transfer (uint principal principal (optional (buff 34))) (response bool uint))
        (get-name () (response (string-ascii 32) uint))
        (get-symbol () (response (string-ascii 32) uint))
        (get-decimals () (response uint uint))
        (get-balance (principal) (response uint uint))
        (get-total-supply () (response uint uint))
        (get-token-uri () (response (optional (string-utf8 256)) uint))
    )
)

;; Gardening Error Codes
(define-constant ERR-NOT-HEAD-GARDENER (err u400))
(define-constant ERR-ALREADY-HARVESTED (err u401))
(define-constant ERR-PLOT-NOT-ASSIGNED (err u402))
(define-constant ERR-INSUFFICIENT-YIELD (err u403))
(define-constant ERR-STOREHOUSE-EMPTY (err u404))
(define-constant ERR-GROWING-SEASON-ENDED (err u405))
(define-constant ERR-NO-SEED-CATALOG (err u406))
(define-constant ERR-CONTAMINATED-SEEDS (err u407))
(define-constant ERR-INVALID-HARVEST-SIZE (err u408))
(define-constant ERR-SEASON-OVERRUN (err u409))
(define-constant ERR-GARDEN-RESTRICTED (err u410))

;; Garden Constants
(define-constant MAX-COMMUNITY-HARVEST u1000000000)
(define-constant MIN-HARVEST-PORTION u1)
(define-constant MAX-GROWING_SEASON u10000)
(define-constant GARDEN-STOREHOUSE (as-contract tx-sender))

;; Garden Management Variables
(define-data-var head-gardener principal tx-sender)
(define-data-var total-seasonal-harvest uint u0)
(define-data-var harvest-distribution-active bool true)
(define-data-var growing-season-end uint u0)
(define-data-var produce-per-collection uint u0)
(define-data-var seed-catalog (optional principal) none)

;; Gardener Records
(define-map assigned-plots principal uint)
(define-map collected-harvest principal uint)
(define-map volunteer-gardeners principal bool)
(define-map certified-seeds principal bool)

;; Private garden validation functions
(define-private (validate-harvest-amount (amount uint))
    (and 
        (>= amount MIN-HARVEST-PORTION)
        (<= amount MAX-COMMUNITY-HARVEST)
    )
)

(define-private (validate-season-duration (duration uint))
    (<= duration MAX-GROWING_SEASON)
)

(define-private (validate-gardener-identity (gardener principal))
    (and
        (not (is-eq gardener GARDEN-STOREHOUSE))
        (not (is-eq gardener (var-get head-gardener)))
    )
)

(define-private (are-seeds-certified (seeds principal))
    (default-to false (map-get? certified-seeds seeds))
)

(define-private (validate-seed-quality (seeds <harvest-token-trait>))
    (let ((seed-source (contract-of seeds)))
        (and 
            (are-seeds-certified seed-source)
            (match (contract-call? seeds get-name)
                success true
                error false)
        )
    )
)

;; Read-only garden functions
(define-read-only (get-harvest-collected (gardener principal))
    (default-to u0 (map-get? collected-harvest gardener))
)

(define-read-only (get-seed-catalog)
    (var-get seed-catalog)
)

(define-read-only (has-assigned-plot (gardener principal))
    (is-some (map-get? assigned-plots gardener))
)

(define-read-only (get-head-gardener)
    (var-get head-gardener)
)

(define-read-only (is-volunteer-gardener (gardener principal))
    (default-to false (map-get? volunteer-gardeners gardener))
)

(define-read-only (get-garden-status)
    (ok {
        total-yield: (var-get total-seasonal-harvest),
        distribution-active: (var-get harvest-distribution-active),
        season-ends: (var-get growing-season-end),
        yield-per-visit: (var-get produce-per-collection)
    })
)

;; Private gardener eligibility check
(define-private (check-harvest-eligibility (gardener principal))
    (and 
        (has-assigned-plot gardener)
        (< (get-harvest-collected gardener) (default-to u0 (map-get? assigned-plots gardener)))
        (var-get harvest-distribution-active)
        (<= block-height (var-get growing-season-end))
    )
)

;; Head gardener administrative functions
(define-public (register-seed-catalog (seeds <harvest-token-trait>))
    (begin
        (asserts! (is-eq tx-sender (var-get head-gardener)) ERR-NOT-HEAD-GARDENER)
        (asserts! (match (contract-call? seeds get-name)
                    success true
                    error false) ERR-CONTAMINATED-SEEDS)
        (let ((seed-source (contract-of seeds)))
            (map-set certified-seeds seed-source true)
            (var-set seed-catalog (some seed-source))
            (ok true)
        )
    )
)

(define-public (plan-growing-season (total-yield uint) (yield-per-visit uint) (season-length uint))
    (begin
        (asserts! (is-eq tx-sender (var-get head-gardener)) ERR-NOT-HEAD-GARDENER)
        (asserts! (validate-harvest-amount total-yield) ERR-INVALID-HARVEST-SIZE)
        (asserts! (validate-harvest-amount yield-per-visit) ERR-INVALID-HARVEST-SIZE)
        (asserts! (validate-season-duration season-length) ERR-SEASON-OVERRUN)
        (asserts! (>= total-yield yield-per-visit) ERR-INVALID-HARVEST-SIZE)
        
        (var-set total-seasonal-harvest total-yield)
        (var-set produce-per-collection yield-per-visit)
        (var-set growing-season-end (+ block-height season-length))
        (var-set harvest-distribution-active true)
        (ok true)
    )
)

(define-public (recruit-volunteer (gardener principal))
    (begin
        (asserts! (is-eq tx-sender (var-get head-gardener)) ERR-NOT-HEAD-GARDENER)
        (asserts! (validate-gardener-identity gardener) ERR-GARDEN-RESTRICTED)
        (asserts! (not (is-volunteer-gardener gardener)) ERR-ALREADY-HARVESTED)
        (map-set volunteer-gardeners gardener true)
        (ok true)
    )
)

(define-public (dismiss-volunteer (gardener principal))
    (begin
        (asserts! (is-eq tx-sender (var-get head-gardener)) ERR-NOT-HEAD-GARDENER)
        (asserts! (validate-gardener-identity gardener) ERR-GARDEN-RESTRICTED)
        (asserts! (is-volunteer-gardener gardener) ERR-PLOT-NOT-ASSIGNED)
        (map-delete volunteer-gardeners gardener)
        (ok true)
    )
)

(define-public (assign-garden-plot (gardener principal) (plot-yield uint))
    (begin
        (asserts! (is-eq tx-sender (var-get head-gardener)) ERR-NOT-HEAD-GARDENER)
        (asserts! (validate-gardener-identity gardener) ERR-GARDEN-RESTRICTED)
        (asserts! (validate-harvest-amount plot-yield) ERR-INVALID-HARVEST-SIZE)
        (map-set assigned-plots gardener plot-yield)
        (ok true)
    )
)

(define-public (harvest-produce (seeds <harvest-token-trait>))
    (let (
        (gardener tx-sender)
        (plot-yield (default-to u0 (map-get? assigned-plots gardener)))
        (already-collected (get-harvest-collected gardener))
        (catalog-source (unwrap! (var-get seed-catalog) ERR-NO-SEED-CATALOG))
    )
        (asserts! (validate-gardener-identity gardener) ERR-GARDEN-RESTRICTED)
        (asserts! (validate-seed-quality seeds) ERR-CONTAMINATED-SEEDS)
        (asserts! (is-eq catalog-source (contract-of seeds)) ERR-CONTAMINATED-SEEDS)
        (asserts! (check-harvest-eligibility gardener) ERR-PLOT-NOT-ASSIGNED)
        (asserts! (>= (- plot-yield already-collected) (var-get produce-per-collection)) ERR-STOREHOUSE-EMPTY)
        
        ;; Record the harvest collection
        (map-set collected-harvest gardener (+ already-collected (var-get produce-per-collection)))
        
        ;; Distribute the harvest tokens
        (as-contract
            (contract-call? seeds transfer
                (var-get produce-per-collection)
                tx-sender
                gardener
                none
            )
        )
    )
)

(define-public (end-growing-season)
    (begin
        (asserts! (is-eq tx-sender (var-get head-gardener)) ERR-NOT-HEAD-GARDENER)
        (var-set harvest-distribution-active false)
        (ok true)
    )
)

;; Emergency gardening functions
(define-public (extend-growing-season (new-season-end uint))
    (begin
        (asserts! (is-eq tx-sender (var-get head-gardener)) ERR-NOT-HEAD-GARDENER)
        (asserts! (validate-season-duration (- new-season-end block-height)) ERR-SEASON-OVERRUN)
        (var-set growing-season-end new-season-end)
        (ok true)
    )
)

(define-public (emergency-harvest-recovery (seeds <harvest-token-trait>) (recovery-amount uint))
    (let ((catalog-source (unwrap! (var-get seed-catalog) ERR-NO-SEED-CATALOG)))
        (asserts! (is-eq tx-sender (var-get head-gardener)) ERR-NOT-HEAD-GARDENER)
        (asserts! (validate-harvest-amount recovery-amount) ERR-INVALID-HARVEST-SIZE)
        (asserts! (validate-seed-quality seeds) ERR-CONTAMINATED-SEEDS)
        (asserts! (is-eq (contract-of seeds) catalog-source) ERR-CONTAMINATED-SEEDS)
        (as-contract
            (contract-call? seeds transfer
                recovery-amount
                tx-sender
                (var-get head-gardener)
                none
            )
        )
    )
)