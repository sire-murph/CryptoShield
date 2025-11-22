;; title: CryptoShield
;; version: 1.0.0
;; summary: Post-quantum cryptography protocol tracking quantum-resistant encryption adoption
;; description: Tracks security tech migration, crypto infrastructure evolution, and quantum-resistant encryption adoption

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-migration-status (err u103))
(define-constant err-invalid-security-level (err u104))
(define-constant err-unauthorized (err u105))

;; Security levels for quantum resistance
(define-constant SECURITY-LEVEL-LOW u1)
(define-constant SECURITY-LEVEL-MEDIUM u2)
(define-constant SECURITY-LEVEL-HIGH u3)
(define-constant SECURITY-LEVEL-QUANTUM-RESISTANT u4)

;; Migration status constants
(define-constant STATUS-PLANNED u1)
(define-constant STATUS-IN-PROGRESS u2)
(define-constant STATUS-COMPLETED u3)
(define-constant STATUS-VERIFIED u4)

;; data vars
(define-data-var total-organizations uint u0)
(define-data-var total-migrations uint u0)
(define-data-var total-quantum-resistant-systems uint u0)

;; data maps

;; Organization registry - tracks entities adopting quantum-resistant crypto
(define-map organizations
    { org-id: uint }
    {
        name: (string-ascii 100),
        admin: principal,
        current-security-level: uint,
        registered-at: uint,
        last-updated: uint,
        is-verified: bool
    }
)

;; Organization lookup by principal
(define-map org-by-principal
    { admin: principal }
    { org-id: uint }
)

;; Migration tracking - monitors security tech migration progress
(define-map migrations
    { migration-id: uint }
    {
        org-id: uint,
        from-security-level: uint,
        to-security-level: uint,
        status: uint,
        initiated-at: uint,
        completed-at: (optional uint),
        verified-by: (optional principal),
        description: (string-ascii 200)
    }
)

;; Quantum-resistant infrastructure registry
(define-map quantum-infrastructure
    { infra-id: uint }
    {
        org-id: uint,
        algorithm-type: (string-ascii 50),
        implementation-date: uint,
        security-level: uint,
        is-active: bool,
        audit-hash: (optional (buff 32))
    }
)

;; Organization migration count
(define-map org-migration-count
    { org-id: uint }
    { count: uint }
)

;; public functions

;; Register a new organization
(define-public (register-organization (name (string-ascii 100)))
    (let
        (
            (new-org-id (+ (var-get total-organizations) u1))
        )
        ;; Check if organization already exists for this principal
        (asserts! (is-none (map-get? org-by-principal { admin: tx-sender })) err-already-exists)

        ;; Register organization
        (map-set organizations
            { org-id: new-org-id }
            {
                name: name,
                admin: tx-sender,
                current-security-level: SECURITY-LEVEL-LOW,
                registered-at: stacks-block-height,
                last-updated: stacks-block-height,
                is-verified: false
            }
        )

        ;; Set lookup map
        (map-set org-by-principal
            { admin: tx-sender }
            { org-id: new-org-id }
        )

        ;; Initialize migration count
        (map-set org-migration-count
            { org-id: new-org-id }
            { count: u0 }
        )

        ;; Update counter
        (var-set total-organizations new-org-id)

        (ok new-org-id)
    )
)

;; Initiate a security migration
(define-public (initiate-migration
    (org-id uint)
    (target-security-level uint)
    (description (string-ascii 200)))
    (let
        (
            (org (unwrap! (map-get? organizations { org-id: org-id }) err-not-found))
            (new-migration-id (+ (var-get total-migrations) u1))
            (current-count (default-to { count: u0 } (map-get? org-migration-count { org-id: org-id })))
        )
        ;; Verify caller is organization admin
        (asserts! (is-eq tx-sender (get admin org)) err-unauthorized)

        ;; Validate target security level
        (asserts! (and (>= target-security-level SECURITY-LEVEL-LOW)
                      (<= target-security-level SECURITY-LEVEL-QUANTUM-RESISTANT))
                 err-invalid-security-level)

        ;; Create migration record
        (map-set migrations
            { migration-id: new-migration-id }
            {
                org-id: org-id,
                from-security-level: (get current-security-level org),
                to-security-level: target-security-level,
                status: STATUS-PLANNED,
                initiated-at: stacks-block-height,
                completed-at: none,
                verified-by: none,
                description: description
            }
        )

        ;; Update migration count
        (map-set org-migration-count
            { org-id: org-id }
            { count: (+ (get count current-count) u1) }
        )

        ;; Update total migrations
        (var-set total-migrations new-migration-id)

        (ok new-migration-id)
    )
)

;; Update migration status
(define-public (update-migration-status
    (migration-id uint)
    (new-status uint))
    (let
        (
            (migration (unwrap! (map-get? migrations { migration-id: migration-id }) err-not-found))
            (org (unwrap! (map-get? organizations { org-id: (get org-id migration) }) err-not-found))
        )
        ;; Verify caller is organization admin
        (asserts! (is-eq tx-sender (get admin org)) err-unauthorized)

        ;; Validate status
        (asserts! (and (>= new-status STATUS-PLANNED)
                      (<= new-status STATUS-VERIFIED))
                 err-invalid-migration-status)

        ;; Update migration
        (map-set migrations
            { migration-id: migration-id }
            (merge migration {
                status: new-status,
                completed-at: (if (is-eq new-status STATUS-COMPLETED)
                                (some stacks-block-height)
                                (get completed-at migration))
            })
        )

        ;; If migration completed, update organization security level
        (if (is-eq new-status STATUS-COMPLETED)
            (begin
                (map-set organizations
                    { org-id: (get org-id migration) }
                    (merge org {
                        current-security-level: (get to-security-level migration),
                        last-updated: stacks-block-height
                    })
                )
                ;; Increment quantum-resistant counter if applicable
                (if (is-eq (get to-security-level migration) SECURITY-LEVEL-QUANTUM-RESISTANT)
                    (var-set total-quantum-resistant-systems
                            (+ (var-get total-quantum-resistant-systems) u1))
                    true
                )
            )
            true
        )

        (ok true)
    )
)

;; Register quantum-resistant infrastructure
(define-public (register-quantum-infrastructure
    (org-id uint)
    (algorithm-type (string-ascii 50))
    (audit-hash (optional (buff 32))))
    (let
        (
            (org (unwrap! (map-get? organizations { org-id: org-id }) err-not-found))
            (infra-id (+ (var-get total-quantum-resistant-systems) u1))
        )
        ;; Verify caller is organization admin
        (asserts! (is-eq tx-sender (get admin org)) err-unauthorized)

        ;; Register infrastructure
        (map-set quantum-infrastructure
            { infra-id: infra-id }
            {
                org-id: org-id,
                algorithm-type: algorithm-type,
                implementation-date: stacks-block-height,
                security-level: SECURITY-LEVEL-QUANTUM-RESISTANT,
                is-active: true,
                audit-hash: audit-hash
            }
        )

        (ok infra-id)
    )
)

;; Verify organization (owner only)
(define-public (verify-organization (org-id uint))
    (let
        (
            (org (unwrap! (map-get? organizations { org-id: org-id }) err-not-found))
        )
        ;; Only contract owner can verify
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        ;; Update organization
        (map-set organizations
            { org-id: org-id }
            (merge org { is-verified: true })
        )

        (ok true)
    )
)

;; Verify migration (owner only)
(define-public (verify-migration (migration-id uint))
    (let
        (
            (migration (unwrap! (map-get? migrations { migration-id: migration-id }) err-not-found))
        )
        ;; Only contract owner can verify
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        ;; Migration must be completed
        (asserts! (is-eq (get status migration) STATUS-COMPLETED) err-invalid-migration-status)

        ;; Update migration
        (map-set migrations
            { migration-id: migration-id }
            (merge migration {
                status: STATUS-VERIFIED,
                verified-by: (some tx-sender)
            })
        )

        (ok true)
    )
)

;; Deactivate quantum infrastructure
(define-public (deactivate-infrastructure (infra-id uint))
    (let
        (
            (infra (unwrap! (map-get? quantum-infrastructure { infra-id: infra-id }) err-not-found))
            (org (unwrap! (map-get? organizations { org-id: (get org-id infra) }) err-not-found))
        )
        ;; Verify caller is organization admin
        (asserts! (is-eq tx-sender (get admin org)) err-unauthorized)

        ;; Deactivate infrastructure
        (map-set quantum-infrastructure
            { infra-id: infra-id }
            (merge infra { is-active: false })
        )

        (ok true)
    )
)

;; read only functions

;; Get organization details
(define-read-only (get-organization (org-id uint))
    (ok (map-get? organizations { org-id: org-id }))
)

;; Get organization by principal
(define-read-only (get-organization-by-principal (admin principal))
    (match (map-get? org-by-principal { admin: admin })
        org-lookup (ok (map-get? organizations { org-id: (get org-id org-lookup) }))
        (ok none)
    )
)

;; Get migration details
(define-read-only (get-migration (migration-id uint))
    (ok (map-get? migrations { migration-id: migration-id }))
)

;; Get quantum infrastructure details
(define-read-only (get-quantum-infrastructure (infra-id uint))
    (ok (map-get? quantum-infrastructure { infra-id: infra-id }))
)

;; Get organization migration count
(define-read-only (get-org-migration-count (org-id uint))
    (ok (default-to { count: u0 } (map-get? org-migration-count { org-id: org-id })))
)

;; Get protocol statistics
(define-read-only (get-protocol-stats)
    (ok {
        total-organizations: (var-get total-organizations),
        total-migrations: (var-get total-migrations),
        total-quantum-resistant-systems: (var-get total-quantum-resistant-systems)
    })
)

;; Check if caller is contract owner
(define-read-only (is-contract-owner (caller principal))
    (ok (is-eq caller contract-owner))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)
