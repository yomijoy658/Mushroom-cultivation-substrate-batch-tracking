;; Mushroom Cultivation Tracker Smart Contract
;; Manages substrate preparation, environmental monitoring, colonization, harvests, and yield optimization

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-status (err u105))

;; Data Variables
(define-data-var batch-counter uint u0)
(define-data-var environmental-log-counter uint u0)
(define-data-var harvest-counter uint u0)

;; Substrate Batch Status
(define-map substrate-batches
    { batch-id: uint }
    {
        farmer: principal,
        substrate-type: (string-ascii 50),
        composition: (string-ascii 200),
        weight-kg: uint,
        preparation-date: uint,
        sterilization-method: (string-ascii 50),
        sterilization-temp: uint,
        sterilization-duration: uint,
        inoculation-date: uint,
        mushroom-strain: (string-ascii 50),
        status: (string-ascii 20),
        colonization-percent: uint,
        contamination-detected: bool,
        contamination-notes: (string-ascii 200),
        created-at: uint
    }
)

;; Environmental Monitoring
(define-map environmental-logs
    { log-id: uint }
    {
        batch-id: uint,
        recorder: principal,
        timestamp: uint,
        temperature-celsius: uint,
        humidity-percent: uint,
        co2-ppm: uint,
        fresh-air-exchanges: uint,
        light-exposure-hours: uint,
        chamber-id: (string-ascii 30),
        notes: (string-ascii 200)
    }
)

;; Harvest Records
(define-map harvest-records
    { harvest-id: uint }
    {
        batch-id: uint,
        harvester: principal,
        harvest-date: uint,
        flush-number: uint,
        yield-kg: uint,
        quality-grade: (string-ascii 20),
        mushroom-count: uint,
        avg-mushroom-weight: uint,
        days-since-inoculation: uint,
        notes: (string-ascii 200)
    }
)

;; Batch Authorization
(define-map batch-permissions
    { batch-id: uint, user: principal }
    { can-edit: bool, can-view: bool }
)

;; Performance Metrics
(define-map batch-metrics
    { batch-id: uint }
    {
        total-yield-kg: uint,
        total-flushes: uint,
        avg-flush-yield: uint,
        best-flush-yield: uint,
        biological-efficiency: uint,
        cycle-duration-days: uint,
        profitability-score: uint
    }
)

;; Read-only functions

(define-read-only (get-substrate-batch (batch-id uint))
    (ok (map-get? substrate-batches { batch-id: batch-id }))
)

(define-read-only (get-environmental-log (log-id uint))
    (ok (map-get? environmental-logs { log-id: log-id }))
)

(define-read-only (get-harvest-record (harvest-id uint))
    (ok (map-get? harvest-records { harvest-id: harvest-id }))
)

(define-read-only (get-batch-metrics (batch-id uint))
    (ok (map-get? batch-metrics { batch-id: batch-id }))
)

(define-read-only (get-batch-counter)
    (ok (var-get batch-counter))
)

(define-read-only (get-harvest-counter)
    (ok (var-get harvest-counter))
)

(define-read-only (check-permission (batch-id uint) (user principal))
    (ok (map-get? batch-permissions { batch-id: batch-id, user: user }))
)

;; Private functions

(define-private (has-batch-access (batch-id uint) (user principal))
    (let ((batch (unwrap! (map-get? substrate-batches { batch-id: batch-id }) false)))
        (or
            (is-eq user (get farmer batch))
            (is-eq user contract-owner)
            (match (map-get? batch-permissions { batch-id: batch-id, user: user })
                perm (get can-edit perm)
                false
            )
        )
    )
)

;; Public functions

;; Create new substrate batch
(define-public (create-substrate-batch
    (substrate-type (string-ascii 50))
    (composition (string-ascii 200))
    (weight-kg uint)
    (sterilization-method (string-ascii 50))
    (sterilization-temp uint)
    (sterilization-duration uint))
    (let
        (
            (new-batch-id (+ (var-get batch-counter) u1))
            (current-time block-height)
        )
        (asserts! (> weight-kg u0) err-invalid-input)
        (asserts! (> sterilization-temp u0) err-invalid-input)
        
        (map-set substrate-batches
            { batch-id: new-batch-id }
            {
                farmer: tx-sender,
                substrate-type: substrate-type,
                composition: composition,
                weight-kg: weight-kg,
                preparation-date: current-time,
                sterilization-method: sterilization-method,
                sterilization-temp: sterilization-temp,
                sterilization-duration: sterilization-duration,
                inoculation-date: u0,
                mushroom-strain: "",
                status: "prepared",
                colonization-percent: u0,
                contamination-detected: false,
                contamination-notes: "",
                created-at: current-time
            }
        )
        
        (var-set batch-counter new-batch-id)
        (ok new-batch-id)
    )
)

;; Inoculate substrate batch
(define-public (inoculate-batch (batch-id uint) (mushroom-strain (string-ascii 50)))
    (let
        (
            (batch (unwrap! (map-get? substrate-batches { batch-id: batch-id }) err-not-found))
            (current-time block-height)
        )
        (asserts! (has-batch-access batch-id tx-sender) err-unauthorized)
        (asserts! (is-eq (get status batch) "prepared") err-invalid-status)
        
        (map-set substrate-batches
            { batch-id: batch-id }
            (merge batch {
                inoculation-date: current-time,
                mushroom-strain: mushroom-strain,
                status: "inoculated"
            })
        )
        (ok true)
    )
)

;; Update colonization progress
(define-public (update-colonization (batch-id uint) (colonization-percent uint))
    (let
        (
            (batch (unwrap! (map-get? substrate-batches { batch-id: batch-id }) err-not-found))
        )
        (asserts! (has-batch-access batch-id tx-sender) err-unauthorized)
        (asserts! (<= colonization-percent u100) err-invalid-input)
        
        (map-set substrate-batches
            { batch-id: batch-id }
            (merge batch {
                colonization-percent: colonization-percent,
                status: (if (>= colonization-percent u100) "colonized" "colonizing")
            })
        )
        (ok true)
    )
)

;; Report contamination
(define-public (report-contamination (batch-id uint) (notes (string-ascii 200)))
    (let
        (
            (batch (unwrap! (map-get? substrate-batches { batch-id: batch-id }) err-not-found))
        )
        (asserts! (has-batch-access batch-id tx-sender) err-unauthorized)
        
        (map-set substrate-batches
            { batch-id: batch-id }
            (merge batch {
                contamination-detected: true,
                contamination-notes: notes,
                status: "contaminated"
            })
        )
        (ok true)
    )
)

;; Log environmental conditions
(define-public (log-environmental-data
    (batch-id uint)
    (temperature-celsius uint)
    (humidity-percent uint)
    (co2-ppm uint)
    (fresh-air-exchanges uint)
    (light-exposure-hours uint)
    (chamber-id (string-ascii 30))
    (notes (string-ascii 200)))
    (let
        (
            (new-log-id (+ (var-get environmental-log-counter) u1))
            (batch (unwrap! (map-get? substrate-batches { batch-id: batch-id }) err-not-found))
        )
        (asserts! (has-batch-access batch-id tx-sender) err-unauthorized)
        (asserts! (<= humidity-percent u100) err-invalid-input)
        
        (map-set environmental-logs
            { log-id: new-log-id }
            {
                batch-id: batch-id,
                recorder: tx-sender,
                timestamp: block-height,
                temperature-celsius: temperature-celsius,
                humidity-percent: humidity-percent,
                co2-ppm: co2-ppm,
                fresh-air-exchanges: fresh-air-exchanges,
                light-exposure-hours: light-exposure-hours,
                chamber-id: chamber-id,
                notes: notes
            }
        )
        
        (var-set environmental-log-counter new-log-id)
        (ok new-log-id)
    )
)

;; Record harvest
(define-public (record-harvest
    (batch-id uint)
    (flush-number uint)
    (yield-kg uint)
    (quality-grade (string-ascii 20))
    (mushroom-count uint)
    (notes (string-ascii 200)))
    (let
        (
            (new-harvest-id (+ (var-get harvest-counter) u1))
            (batch (unwrap! (map-get? substrate-batches { batch-id: batch-id }) err-not-found))
            (inoculation-date (get inoculation-date batch))
            (days-since-inoculation (- block-height inoculation-date))
            (avg-weight (if (> mushroom-count u0) (/ yield-kg mushroom-count) u0))
        )
        (asserts! (has-batch-access batch-id tx-sender) err-unauthorized)
        (asserts! (> inoculation-date u0) err-invalid-status)
        (asserts! (> yield-kg u0) err-invalid-input)
        
        (map-set harvest-records
            { harvest-id: new-harvest-id }
            {
                batch-id: batch-id,
                harvester: tx-sender,
                harvest-date: block-height,
                flush-number: flush-number,
                yield-kg: yield-kg,
                quality-grade: quality-grade,
                mushroom-count: mushroom-count,
                avg-mushroom-weight: avg-weight,
                days-since-inoculation: days-since-inoculation,
                notes: notes
            }
        )
        
        (map-set substrate-batches
            { batch-id: batch-id }
            (merge batch { status: "harvesting" })
        )
        
        (var-set harvest-counter new-harvest-id)
        (unwrap! (update-batch-metrics batch-id flush-number yield-kg) err-invalid-input)
        (ok new-harvest-id)
    )
)

;; Update batch performance metrics
(define-private (update-batch-metrics (batch-id uint) (flush-number uint) (yield-kg uint))
    (let
        (
            (current-metrics (default-to
                { total-yield-kg: u0, total-flushes: u0, avg-flush-yield: u0, best-flush-yield: u0, biological-efficiency: u0, cycle-duration-days: u0, profitability-score: u0 }
                (map-get? batch-metrics { batch-id: batch-id })
            ))
            (new-total-yield (+ (get total-yield-kg current-metrics) yield-kg))
            (new-total-flushes (+ (get total-flushes current-metrics) u1))
            (new-avg-yield (/ new-total-yield new-total-flushes))
            (new-best-yield (if (> yield-kg (get best-flush-yield current-metrics)) yield-kg (get best-flush-yield current-metrics)))
        )
        
        (map-set batch-metrics
            { batch-id: batch-id }
            {
                total-yield-kg: new-total-yield,
                total-flushes: new-total-flushes,
                avg-flush-yield: new-avg-yield,
                best-flush-yield: new-best-yield,
                biological-efficiency: (get biological-efficiency current-metrics),
                cycle-duration-days: (get cycle-duration-days current-metrics),
                profitability-score: (get profitability-score current-metrics)
            }
        )
        (ok true)
    )
)

;; Grant batch access permission
(define-public (grant-batch-permission (batch-id uint) (user principal) (can-edit bool))
    (let
        (
            (batch (unwrap! (map-get? substrate-batches { batch-id: batch-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get farmer batch)) err-unauthorized)
        
        (map-set batch-permissions
            { batch-id: batch-id, user: user }
            { can-edit: can-edit, can-view: true }
        )
        (ok true)
    )
)

;; Complete batch cycle
(define-public (complete-batch (batch-id uint))
    (let
        (
            (batch (unwrap! (map-get? substrate-batches { batch-id: batch-id }) err-not-found))
        )
        (asserts! (has-batch-access batch-id tx-sender) err-unauthorized)
        
        (map-set substrate-batches
            { batch-id: batch-id }
            (merge batch { status: "completed" })
        )
        (ok true)
    )
)

