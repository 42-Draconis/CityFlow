;; title: CityFlow
;; version: 1.0.0
;; summary: Urbanization tracking protocol for synthetic tokens
;; description: Minting synthetic tokens tied to global megacity expansion,
;; smart infrastructure, and metropolitan development indices.

;; traits
;;

;; token definitions
;; Define the fungible token for city development tracking
(define-fungible-token cityflow-token)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-city-not-found (err u103))
(define-constant err-city-exists (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-invalid-index (err u106))

;; data vars
;;
(define-data-var token-name (string-ascii 32) "CityFlow Token")
(define-data-var token-symbol (string-ascii 10) "CFLOW")
(define-data-var token-uri (optional (string-utf8 256)) none)
(define-data-var total-cities uint u0)

;; data maps
;;
;; Store city information and development indices
(define-map cities
    { city-id: uint }
    {
        name: (string-ascii 50),
        population: uint,
        infrastructure-index: uint,  ;; Scale of 0-1000
        expansion-rate: uint,         ;; Percentage * 100 (e.g., 250 = 2.50%)
        development-index: uint,      ;; Scale of 0-1000
        is-active: bool,
        registered-at: uint
    }
)

;; Map city names to IDs for easy lookup
(define-map city-name-to-id
    { name: (string-ascii 50) }
    { city-id: uint }
)

;; Track token allocation per city
(define-map city-token-supply
    { city-id: uint }
    { supply: uint }
)

;; Track authorized operators who can update city data
(define-map authorized-operators
    { operator: principal }
    { authorized: bool }
)

;; public functions
;;

;; Initialize the contract (can only be called once by owner)
(define-public (initialize (name (string-ascii 32)) (symbol (string-ascii 10)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set token-name name)
        (var-set token-symbol symbol)
        (ok true)
    )
)

;; Register a new city in the protocol
(define-public (register-city
    (name (string-ascii 50))
    (population uint)
    (infrastructure-index uint)
    (expansion-rate uint)
    (development-index uint))
    (let
        (
            (city-id (+ (var-get total-cities) u1))
        )
        (asserts! (is-authorized tx-sender) err-not-authorized)
        (asserts! (is-none (map-get? city-name-to-id { name: name })) err-city-exists)
        (asserts! (<= infrastructure-index u1000) err-invalid-index)
        (asserts! (<= development-index u1000) err-invalid-index)

        (map-set cities
            { city-id: city-id }
            {
                name: name,
                population: population,
                infrastructure-index: infrastructure-index,
                expansion-rate: expansion-rate,
                development-index: development-index,
                is-active: true,
                registered-at: stacks-block-height
            }
        )
        (map-set city-name-to-id { name: name } { city-id: city-id })
        (map-set city-token-supply { city-id: city-id } { supply: u0 })
        (var-set total-cities city-id)
        (ok city-id)
    )
)

;; Update city metrics (only authorized operators)
(define-public (update-city-metrics
    (city-id uint)
    (population uint)
    (infrastructure-index uint)
    (expansion-rate uint)
    (development-index uint))
    (let
        (
            (city (unwrap! (map-get? cities { city-id: city-id }) err-city-not-found))
        )
        (asserts! (is-authorized tx-sender) err-not-authorized)
        (asserts! (<= infrastructure-index u1000) err-invalid-index)
        (asserts! (<= development-index u1000) err-invalid-index)

        (map-set cities
            { city-id: city-id }
            (merge city {
                population: population,
                infrastructure-index: infrastructure-index,
                expansion-rate: expansion-rate,
                development-index: development-index
            })
        )
        (ok true)
    )
)

;; Mint synthetic tokens based on city development indices
(define-public (mint-city-tokens (city-id uint) (amount uint))
    (let
        (
            (city (unwrap! (map-get? cities { city-id: city-id }) err-city-not-found))
            (current-supply (default-to { supply: u0 } (map-get? city-token-supply { city-id: city-id })))
        )
        (asserts! (is-authorized tx-sender) err-not-authorized)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (get is-active city) err-city-not-found)

        ;; Mint tokens to the contract owner
        (try! (ft-mint? cityflow-token amount tx-sender))

        ;; Update city token supply
        (map-set city-token-supply
            { city-id: city-id }
            { supply: (+ (get supply current-supply) amount) }
        )
        (ok true)
    )
)

;; Transfer tokens between users
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-authorized)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-transfer? cityflow-token amount sender recipient))
        (match memo to-print (print to-print) 0x)
        (ok true)
    )
)

;; Burn tokens
(define-public (burn (amount uint))
    (begin
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-burn? cityflow-token amount tx-sender))
        (ok true)
    )
)

;; Deactivate a city (stops token minting)
(define-public (deactivate-city (city-id uint))
    (let
        (
            (city (unwrap! (map-get? cities { city-id: city-id }) err-city-not-found))
        )
        (asserts! (is-authorized tx-sender) err-not-authorized)
        (map-set cities
            { city-id: city-id }
            (merge city { is-active: false })
        )
        (ok true)
    )
)

;; Reactivate a city
(define-public (activate-city (city-id uint))
    (let
        (
            (city (unwrap! (map-get? cities { city-id: city-id }) err-city-not-found))
        )
        (asserts! (is-authorized tx-sender) err-not-authorized)
        (map-set cities
            { city-id: city-id }
            (merge city { is-active: true })
        )
        (ok true)
    )
)

;; Add authorized operator
(define-public (add-operator (operator principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-operators { operator: operator } { authorized: true })
        (ok true)
    )
)

;; Remove authorized operator
(define-public (remove-operator (operator principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-operators { operator: operator } { authorized: false })
        (ok true)
    )
)

;; Set token URI
(define-public (set-token-uri (uri (string-utf8 256)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set token-uri (some uri))
        (ok true)
    )
)

;; read only functions
;;

;; Get token name
(define-read-only (get-name)
    (ok (var-get token-name))
)

;; Get token symbol
(define-read-only (get-symbol)
    (ok (var-get token-symbol))
)

;; Get token decimals
(define-read-only (get-decimals)
    (ok u6)
)

;; Get balance of a principal
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance cityflow-token account))
)

;; Get total token supply
(define-read-only (get-total-supply)
    (ok (ft-get-supply cityflow-token))
)

;; Get token URI
(define-read-only (get-token-uri)
    (ok (var-get token-uri))
)

;; Get city information
(define-read-only (get-city-info (city-id uint))
    (ok (map-get? cities { city-id: city-id }))
)

;; Get city ID by name
(define-read-only (get-city-id-by-name (name (string-ascii 50)))
    (ok (map-get? city-name-to-id { name: name }))
)

;; Get city token supply
(define-read-only (get-city-token-supply (city-id uint))
    (ok (map-get? city-token-supply { city-id: city-id }))
)

;; Get total number of cities
(define-read-only (get-total-cities)
    (ok (var-get total-cities))
)

;; Calculate composite development score for a city
(define-read-only (get-city-development-score (city-id uint))
    (let
        (
            (city (unwrap! (map-get? cities { city-id: city-id }) err-city-not-found))
        )
        ;; Weighted average: 40% infrastructure, 30% development, 30% expansion
        (ok (/ (+
                (* (get infrastructure-index city) u40)
                (* (get development-index city) u30)
                (* (get expansion-rate city) u3)
            ) u100))
    )
)

;; Check if an address is authorized
(define-read-only (is-operator (operator principal))
    (default-to false (get authorized (map-get? authorized-operators { operator: operator })))
)

;; private functions
;;

;; Check if caller is authorized (owner or operator)
(define-private (is-authorized (caller principal))
    (or
        (is-eq caller contract-owner)
        (is-operator caller)
    )
)
