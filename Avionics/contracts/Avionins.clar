;; Avionics - Aircraft Electronics Systems Smart Contract
;; Comprehensive avionics data management and monitoring platform

;; Error constants
(define-constant ERR_UNAUTHORIZED (err u300))
(define-constant ERR_INVALID_DATA (err u301))
(define-constant ERR_SYSTEM_NOT_FOUND (err u302))
(define-constant ERR_INVALID_PARAMETERS (err u303))
(define-constant ERR_TECHNICIAN_NOT_AUTHORIZED (err u304))
(define-constant ERR_STALE_DATA (err u305))
(define-constant ERR_DUPLICATE_ENTRY (err u306))
(define-constant ERR_INSUFFICIENT_PAYMENT (err u307))
(define-constant ERR_INVALID_AIRCRAFT (err u308))
(define-constant ERR_SYSTEM_OFFLINE (err u309))
(define-constant ERR_CALIBRATION_REQUIRED (err u310))
(define-constant ERR_MAINTENANCE_OVERDUE (err u311))

;; Contract constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant MAX_SENSOR_AGE_BLOCKS u72) ;; ~12 hours
(define-constant MIN_TECHNICIAN_STAKE u500000) ;; 0.5 STX
(define-constant SYSTEM_CHECK_COST u50000) ;; 0.05 STX per query
(define-constant CRITICAL_THRESHOLD u95) ;; 95% for critical systems
(define-constant WARNING_THRESHOLD u85) ;; 85% for warnings

;; Data variables
(define-data-var total-aircraft-registered uint u0)
(define-data-var total-systems-monitored uint u0)
(define-data-var active-technicians uint u0)
(define-data-var contract-revenue uint u0)
(define-data-var emergency-alerts-count uint u0)

;; Avionics system data structure
(define-map avionics-systems
  { 
    aircraft-id: (string-ascii 12),
    system-id: (string-ascii 15) 
  }
  {
    system-name: (string-ascii 25),
    system-type: (string-ascii 12), ;; navigation, comm, flight-ctrl
    manufacturer: (string-ascii 15),
    model: (string-ascii 12),
    serial-number: (string-ascii 20),
    installation-date: uint,
    last-maintenance: uint,
    next-maintenance-due: uint,
    operational-status: (string-ascii 8), ;; active, inactive, maint, fault
    criticality-level: uint, ;; 1-5 scale (5 being most critical)
    firmware-version: (string-ascii 8),
    reported-by: principal,
    last-updated: uint
  }
)

;; Real-time sensor data
(define-map sensor-readings
  {
    aircraft-id: (string-ascii 12),
    sensor-id: (string-ascii 15),
    timestamp: uint
  }
  {
    sensor-type: (string-ascii 12), ;; altitude, speed, temp, pressure
    reading-value: uint,
    unit: (string-ascii 8),
    status: (string-ascii 8), ;; normal, warning, critical, fault
    calibration-date: uint,
    accuracy-percentage: uint,
    reported-by: principal,
    flight-phase: (string-ascii 8) ;; takeoff, cruise, landing, ground
  }
)

;; Aircraft electronics inventory
(define-map aircraft-registry
  { aircraft-id: (string-ascii 12) }
  {
    tail-number: (string-ascii 8),
    aircraft-type: (string-ascii 12),
    operator: (string-ascii 20),
    systems-count: uint,
    active-systems: uint,
    last-inspection: uint,
    next-inspection-due: uint,
    airworthiness-status: (string-ascii 8),
    registered-by: principal,
    registration-date: uint
  }
)

;; Authorized technicians registry
(define-map certified-technicians
  { technician: principal }
  {
    certification-level: (string-ascii 12), ;; basic, advanced, expert, inspector
    license-number: (string-ascii 15),
    specializations: (list 5 (string-ascii 12)),
    stake-amount: uint,
    systems-serviced: uint,
    accuracy-score: uint, ;; 0-100
    is-active: bool,
    certified-at: uint,
    last-activity: uint
  }
)

;; Maintenance records
(define-map maintenance-log
  {
    aircraft-id: (string-ascii 12),
    system-id: (string-ascii 15),
    maintenance-id: (string-ascii 20)
  }
  {
    maintenance-type: (string-ascii 12), ;; routine, repair, upgrade, calib
    description: (string-ascii 80),
    technician: principal,
    start-time: uint,
    completion-time: (optional uint),
    parts-replaced: (list 5 (string-ascii 15)),
    test-results: (string-ascii 40),
    next-service-due: uint,
    cost: uint,
    status: (string-ascii 8) ;; scheduled, progress, complete, failed
  }
)

;; System alerts and notifications
(define-map system-alerts
  {
    aircraft-id: (string-ascii 12),
    alert-id: (string-ascii 20)
  }
  {
    alert-type: (string-ascii 8), ;; warning, critical, maint, fault
    system-affected: (string-ascii 15),
    message: (string-ascii 80),
    severity-level: uint, ;; 1-5 scale
    triggered-at: uint,
    acknowledged-by: (optional principal),
    resolved-at: (optional uint),
    resolution-notes: (optional (string-ascii 60))
  }
)

;; Performance analytics
(define-map system-performance
  {
    aircraft-id: (string-ascii 12),
    system-id: (string-ascii 15),
    date: uint
  }
  {
    uptime-percentage: uint,
    fault-count: uint,
    avg-response-time: uint, ;; milliseconds
    efficiency-rating: uint, ;; 0-100
    maintenance-hours: uint,
    operational-hours: uint,
    performance-trend: (string-ascii 8) ;; improve, stable, decline
  }
)

;; Read-only functions

(define-read-only (get-avionics-system (aircraft-id (string-ascii 12)) (system-id (string-ascii 15)))
  (map-get? avionics-systems { aircraft-id: aircraft-id, system-id: system-id })
)

(define-read-only (get-sensor-reading (aircraft-id (string-ascii 12)) (sensor-id (string-ascii 15)) (timestamp uint))
  (map-get? sensor-readings { aircraft-id: aircraft-id, sensor-id: sensor-id, timestamp: timestamp })
)

(define-read-only (get-aircraft-info (aircraft-id (string-ascii 12)))
  (map-get? aircraft-registry { aircraft-id: aircraft-id })
)

(define-read-only (get-technician-info (technician principal))
  (map-get? certified-technicians { technician: technician })
)

(define-read-only (get-maintenance-record (aircraft-id (string-ascii 12)) (system-id (string-ascii 15)) (maintenance-id (string-ascii 20)))
  (map-get? maintenance-log { aircraft-id: aircraft-id, system-id: system-id, maintenance-id: maintenance-id })
)

(define-read-only (get-system-alert (aircraft-id (string-ascii 12)) (alert-id (string-ascii 20)))
  (map-get? system-alerts { aircraft-id: aircraft-id, alert-id: alert-id })
)

(define-read-only (get-system-performance (aircraft-id (string-ascii 12)) (system-id (string-ascii 15)) (date uint))
  (map-get? system-performance { aircraft-id: aircraft-id, system-id: system-id, date: date })
)

(define-read-only (get-contract-stats)
  {
    total-aircraft: (var-get total-aircraft-registered),
    total-systems: (var-get total-systems-monitored),
    active-technicians: (var-get active-technicians),
    revenue: (var-get contract-revenue),
    emergency-alerts: (var-get emergency-alerts-count)
  }
)

(define-read-only (calculate-system-health (uptime uint) (fault-count uint) (efficiency uint))
  (let (
    (uptime-score (if (>= uptime u95) u30 (if (>= uptime u85) u20 u10)))
    (fault-score (if (<= fault-count u2) u30 (if (<= fault-count u5) u20 u10)))
    (efficiency-score (if (>= efficiency u90) u40 (if (>= efficiency u75) u30 u20)))
  )
    (+ uptime-score fault-score efficiency-score)
  )
)

(define-read-only (is-sensor-data-fresh (timestamp uint))
  (<= (- stacks-block-height timestamp) MAX_SENSOR_AGE_BLOCKS)
)

(define-read-only (is-maintenance-overdue (next-due uint))
  (> stacks-block-height next-due)
)

;; Private helper functions

(define-private (is-authorized-technician (technician principal))
  (match (map-get? certified-technicians { technician: technician })
    tech-data (get is-active tech-data)
    false
  )
)

(define-private (generate-alert-id (aircraft-id (string-ascii 12)) (system-id (string-ascii 15)))
  (let (
    (block-num (mod stacks-block-height u99))
    (aircraft-short (unwrap-panic (slice? aircraft-id u0 u5)))
    (system-short (unwrap-panic (slice? system-id u0 u5)))
    (block-str (if (< block-num u10) "A" "B"))
    (alert-id-full (concat aircraft-short (concat "-" (concat system-short block-str))))
  )
    (unwrap-panic (as-max-len? alert-id-full u20))
  )
)

(define-private (update-system-status (aircraft-id (string-ascii 12)) (system-id (string-ascii 15)) (new-status (string-ascii 8)))
  (let (
    (current-system (unwrap! (map-get? avionics-systems { aircraft-id: aircraft-id, system-id: system-id }) false))
  )
    (map-set avionics-systems { aircraft-id: aircraft-id, system-id: system-id }
      (merge current-system {
        operational-status: new-status,
        last-updated: stacks-block-height
      })
    )
    true
  )
)

(define-private (trigger-critical-alert (aircraft-id (string-ascii 12)) (system-id (string-ascii 15)) (message (string-ascii 80)))
  (let (
    (alert-id (generate-alert-id aircraft-id system-id))
  )
    (map-set system-alerts { aircraft-id: aircraft-id, alert-id: alert-id }
      {
        alert-type: "critical",
        system-affected: system-id,
        message: message,
        severity-level: u5,
        triggered-at: stacks-block-height,
        acknowledged-by: none,
        resolved-at: none,
        resolution-notes: none
      }
    )
    (var-set emergency-alerts-count (+ (var-get emergency-alerts-count) u1))
    true
  )
)

;; Public functions

;; Register new technician
(define-public (register-technician 
  (certification-level (string-ascii 12))
  (license-number (string-ascii 15))
  (specializations (list 5 (string-ascii 12)))
  (stake-amount uint)
)
  (begin
    (asserts! (>= stake-amount MIN_TECHNICIAN_STAKE) ERR_INSUFFICIENT_PAYMENT)
    (asserts! (is-none (map-get? certified-technicians { technician: tx-sender })) ERR_DUPLICATE_ENTRY)
    (asserts! (and (>= (len certification-level) u1) (<= (len certification-level) u12)) ERR_INVALID_PARAMETERS)
    (asserts! (and (>= (len license-number) u1) (<= (len license-number) u15)) ERR_INVALID_PARAMETERS)
    
    ;; Transfer stake
    (try! (stx-transfer? stake-amount tx-sender (as-contract tx-sender)))
    
    ;; Register technician
    (map-set certified-technicians { technician: tx-sender }
      {
        certification-level: certification-level,
        license-number: license-number,
        specializations: specializations,
        stake-amount: stake-amount,
        systems-serviced: u0,
        accuracy-score: u100,
        is-active: true,
        certified-at: stacks-block-height,
        last-activity: stacks-block-height
      }
    )
    
    (var-set active-technicians (+ (var-get active-technicians) u1))
    (ok true)
  )
)

;; Register aircraft
(define-public (register-aircraft
  (aircraft-id (string-ascii 12))
  (tail-number (string-ascii 8))
  (aircraft-type (string-ascii 12))
  (operator (string-ascii 20))
  (airworthiness-status (string-ascii 8))
)
  (begin
    (asserts! (is-authorized-technician tx-sender) ERR_TECHNICIAN_NOT_AUTHORIZED)
    (asserts! (is-none (map-get? aircraft-registry { aircraft-id: aircraft-id })) ERR_DUPLICATE_ENTRY)
    (asserts! (and (>= (len aircraft-id) u1) (<= (len aircraft-id) u12)) ERR_INVALID_PARAMETERS)
    (asserts! (and (>= (len tail-number) u1) (<= (len tail-number) u8)) ERR_INVALID_PARAMETERS)
    
    (map-set aircraft-registry { aircraft-id: aircraft-id }
      {
        tail-number: tail-number,
        aircraft-type: aircraft-type,
        operator: operator,
        systems-count: u0,
        active-systems: u0,
        last-inspection: stacks-block-height,
        next-inspection-due: (+ stacks-block-height u4320), ;; ~30 days
        airworthiness-status: airworthiness-status,
        registered-by: tx-sender,
        registration-date: stacks-block-height
      }
    )
    
    (var-set total-aircraft-registered (+ (var-get total-aircraft-registered) u1))
    (ok aircraft-id)
  )
)

;; Register avionics system
(define-public (register-avionics-system
  (aircraft-id (string-ascii 12))
  (system-id (string-ascii 15))
  (system-name (string-ascii 25))
  (system-type (string-ascii 12))
  (manufacturer (string-ascii 15))
  (model (string-ascii 12))
  (serial-number (string-ascii 20))
  (criticality-level uint)
  (firmware-version (string-ascii 8))
)
  (let (
    (aircraft-data (unwrap! (map-get? aircraft-registry { aircraft-id: aircraft-id }) ERR_INVALID_AIRCRAFT))
  )
    (asserts! (is-authorized-technician tx-sender) ERR_TECHNICIAN_NOT_AUTHORIZED)
    (asserts! (is-none (map-get? avionics-systems { aircraft-id: aircraft-id, system-id: system-id })) ERR_DUPLICATE_ENTRY)
    (asserts! (and (>= criticality-level u1) (<= criticality-level u5)) ERR_INVALID_PARAMETERS)
    (asserts! (and (>= (len system-name) u1) (<= (len system-name) u25)) ERR_INVALID_PARAMETERS)
    
    ;; Register system
    (map-set avionics-systems { aircraft-id: aircraft-id, system-id: system-id }
      {
        system-name: system-name,
        system-type: system-type,
        manufacturer: manufacturer,
        model: model,
        serial-number: serial-number,
        installation-date: stacks-block-height,
        last-maintenance: stacks-block-height,
        next-maintenance-due: (+ stacks-block-height u2160), ;; ~15 days
        operational-status: "active",
        criticality-level: criticality-level,
        firmware-version: firmware-version,
        reported-by: tx-sender,
        last-updated: stacks-block-height
      }
    )
    
    ;; Update aircraft registry
    (map-set aircraft-registry { aircraft-id: aircraft-id }
      (merge aircraft-data {
        systems-count: (+ (get systems-count aircraft-data) u1),
        active-systems: (+ (get active-systems aircraft-data) u1)
      })
    )
    
    (var-set total-systems-monitored (+ (var-get total-systems-monitored) u1))
    (ok system-id)
  )
)

;; Submit sensor reading
(define-public (submit-sensor-reading
  (aircraft-id (string-ascii 12))
  (sensor-id (string-ascii 15))
  (sensor-type (string-ascii 12))
  (reading-value uint)
  (unit (string-ascii 8))
  (status (string-ascii 8))
  (accuracy-percentage uint)
  (flight-phase (string-ascii 8))
)
  (let (
    (timestamp stacks-block-height)
    (aircraft-data (unwrap! (map-get? aircraft-registry { aircraft-id: aircraft-id }) ERR_INVALID_AIRCRAFT))
  )
    (asserts! (is-authorized-technician tx-sender) ERR_TECHNICIAN_NOT_AUTHORIZED)
    (asserts! (<= accuracy-percentage u100) ERR_INVALID_PARAMETERS)
    (asserts! (and (>= (len sensor-type) u1) (<= (len sensor-type) u12)) ERR_INVALID_PARAMETERS)
    
    ;; Store sensor reading
    (map-set sensor-readings { aircraft-id: aircraft-id, sensor-id: sensor-id, timestamp: timestamp }
      {
        sensor-type: sensor-type,
        reading-value: reading-value,
        unit: unit,
        status: status,
        calibration-date: (- stacks-block-height u1440), ;; Assume calibrated 10 days ago
        accuracy-percentage: accuracy-percentage,
        reported-by: tx-sender,
        flight-phase: flight-phase
      }
    )
    
    ;; Trigger alerts for critical readings
    (if (is-eq status "critical")
      (trigger-critical-alert aircraft-id sensor-id "Critical sensor reading detected")
      true
    )
    
    (ok timestamp)
  )
)

;; Schedule maintenance
(define-public (schedule-maintenance
  (aircraft-id (string-ascii 12))
  (system-id (string-ascii 15))
  (maintenance-id (string-ascii 20))
  (maintenance-type (string-ascii 12))
  (description (string-ascii 80))
  (scheduled-time uint)
)
  (let (
    (system-data (unwrap! (map-get? avionics-systems { aircraft-id: aircraft-id, system-id: system-id }) ERR_SYSTEM_NOT_FOUND))
  )
    (asserts! (is-authorized-technician tx-sender) ERR_TECHNICIAN_NOT_AUTHORIZED)
    (asserts! (is-none (map-get? maintenance-log { aircraft-id: aircraft-id, system-id: system-id, maintenance-id: maintenance-id })) ERR_DUPLICATE_ENTRY)
    (asserts! (> scheduled-time stacks-block-height) ERR_INVALID_PARAMETERS)
    
    (map-set maintenance-log { aircraft-id: aircraft-id, system-id: system-id, maintenance-id: maintenance-id }
      {
        maintenance-type: maintenance-type,
        description: description,
        technician: tx-sender,
        start-time: scheduled-time,
        completion-time: none,
        parts-replaced: (list),
        test-results: "",
        next-service-due: (+ scheduled-time u4320), ;; ~30 days after completion
        cost: u0,
        status: "schedule"
      }
    )
    
    (ok maintenance-id)
  )
)

;; Complete maintenance
(define-public (complete-maintenance
  (aircraft-id (string-ascii 12))
  (system-id (string-ascii 15))
  (maintenance-id (string-ascii 20))
  (parts-replaced (list 5 (string-ascii 15)))
  (test-results (string-ascii 40))
  (cost uint)
)
  (let (
    (maintenance-data (unwrap! (map-get? maintenance-log { aircraft-id: aircraft-id, system-id: system-id, maintenance-id: maintenance-id }) ERR_SYSTEM_NOT_FOUND))
    (system-data (unwrap! (map-get? avionics-systems { aircraft-id: aircraft-id, system-id: system-id }) ERR_SYSTEM_NOT_FOUND))
  )
    (asserts! (is-eq (get technician maintenance-data) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status maintenance-data) "progress") ERR_INVALID_DATA)
    
    ;; Update maintenance record
    (map-set maintenance-log { aircraft-id: aircraft-id, system-id: system-id, maintenance-id: maintenance-id }
      (merge maintenance-data {
        completion-time: (some stacks-block-height),
        parts-replaced: parts-replaced,
        test-results: test-results,
        cost: cost,
        status: "complete"
      })
    )
    
    ;; Update system maintenance dates
    (map-set avionics-systems { aircraft-id: aircraft-id, system-id: system-id }
      (merge system-data {
        last-maintenance: stacks-block-height,
        next-maintenance-due: (+ stacks-block-height u4320),
        operational-status: "active",
        last-updated: stacks-block-height
      })
    )
    
    ;; Update technician stats
    (let (
      (tech-data (unwrap-panic (map-get? certified-technicians { technician: tx-sender })))
    )
      (map-set certified-technicians { technician: tx-sender }
        (merge tech-data {
          systems-serviced: (+ (get systems-serviced tech-data) u1),
          last-activity: stacks-block-height
        })
      )
    )
    
    (ok true)
  )
)

;; Start maintenance
(define-public (start-maintenance
  (aircraft-id (string-ascii 12))
  (system-id (string-ascii 15))
  (maintenance-id (string-ascii 20))
)
  (let (
    (maintenance-data (unwrap! (map-get? maintenance-log { aircraft-id: aircraft-id, system-id: system-id, maintenance-id: maintenance-id }) ERR_SYSTEM_NOT_FOUND))
  )
    (asserts! (is-eq (get technician maintenance-data) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (is-eq (get status maintenance-data) "schedule") ERR_INVALID_DATA)
    
    ;; Update maintenance status
    (map-set maintenance-log { aircraft-id: aircraft-id, system-id: system-id, maintenance-id: maintenance-id }
      (merge maintenance-data { status: "progress" })
    )
    
    ;; Update system status
    (update-system-status aircraft-id system-id "maint")
    
    (ok true)
  )
)

;; Query system status (paid service)
(define-public (query-system-status (aircraft-id (string-ascii 12)) (system-id (string-ascii 15)))
  (let (
    (system-data (unwrap! (map-get? avionics-systems { aircraft-id: aircraft-id, system-id: system-id }) ERR_SYSTEM_NOT_FOUND))
  )
    ;; Charge for query
    (try! (stx-transfer? SYSTEM_CHECK_COST tx-sender (as-contract tx-sender)))
    (var-set contract-revenue (+ (var-get contract-revenue) SYSTEM_CHECK_COST))
    
    (ok system-data)
  )
)

;; Acknowledge alert
(define-public (acknowledge-alert (aircraft-id (string-ascii 12)) (alert-id (string-ascii 20)))
  (let (
    (alert-data (unwrap! (map-get? system-alerts { aircraft-id: aircraft-id, alert-id: alert-id }) ERR_SYSTEM_NOT_FOUND))
  )
    (asserts! (is-authorized-technician tx-sender) ERR_TECHNICIAN_NOT_AUTHORIZED)
    (asserts! (is-none (get acknowledged-by alert-data)) ERR_INVALID_DATA)
    
    (map-set system-alerts { aircraft-id: aircraft-id, alert-id: alert-id }
      (merge alert-data { acknowledged-by: (some tx-sender) })
    )
    
    (ok true)
  )
)

;; Resolve alert
(define-public (resolve-alert 
  (aircraft-id (string-ascii 12)) 
  (alert-id (string-ascii 20))
  (resolution-notes (string-ascii 60))
)
  (let (
    (alert-data (unwrap! (map-get? system-alerts { aircraft-id: aircraft-id, alert-id: alert-id }) ERR_SYSTEM_NOT_FOUND))
  )
    (asserts! (is-authorized-technician tx-sender) ERR_TECHNICIAN_NOT_AUTHORIZED)
    (asserts! (is-some (get acknowledged-by alert-data)) ERR_INVALID_DATA)
    (asserts! (is-none (get resolved-at alert-data)) ERR_INVALID_DATA)
    
    (map-set system-alerts { aircraft-id: aircraft-id, alert-id: alert-id }
      (merge alert-data {
        resolved-at: (some stacks-block-height),
        resolution-notes: (some resolution-notes)
      })
    )
    
    (ok true)
  )
)

;; Admin functions

;; Update technician status
(define-public (update-technician-status (technician principal) (is-active bool))
  (let (
    (tech-data (unwrap! (map-get? certified-technicians { technician: technician }) ERR_TECHNICIAN_NOT_AUTHORIZED))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (map-set certified-technicians { technician: technician }
      (merge tech-data { is-active: is-active })
    )
    
    (if is-active
      (var-set active-technicians (+ (var-get active-technicians) u1))
      (var-set active-technicians (- (var-get active-technicians) u1))
    )
    
    (ok true)
  )
)

;; Emergency system shutdown
(define-public (emergency-shutdown (aircraft-id (string-ascii 12)) (system-id (string-ascii 15)))
  (let (
    (system-data (unwrap! (map-get? avionics-systems { aircraft-id: aircraft-id, system-id: system-id }) ERR_SYSTEM_NOT_FOUND))
  )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (update-system-status aircraft-id system-id "inactive")
    (trigger-critical-alert aircraft-id system-id "Emergency shutdown initiated by admin")
    
    (ok true)
  )
)

;; Withdraw contract revenue
(define-public (withdraw-revenue (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (<= amount (var-get contract-revenue)) ERR_INSUFFICIENT_PAYMENT)
    
    (try! (as-contract (stx-transfer? amount tx-sender CONTRACT_OWNER)))
    (var-set contract-revenue (- (var-get contract-revenue) amount))
    
    (ok amount)
  )
)