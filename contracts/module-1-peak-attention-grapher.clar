;; title: module-1-peak-attention-grapher
;; version: 1.0.0
;; summary: Charts enthusiasm decay after the intro video
;; description: Tracks student engagement levels throughout a course with focus on
;;              the dramatic drop-off that occurs after initial content consumption

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-enrolled (err u101))
(define-constant err-already-enrolled (err u102))
(define-constant err-invalid-score (err u103))
(define-constant err-invalid-percentage (err u104))
(define-constant err-course-not-found (err u105))
(define-constant err-no-data-points (err u106))

(define-constant max-engagement-score u100)
(define-constant min-engagement-score u0)

;; data vars
(define-data-var total-courses uint u0)
(define-data-var total-enrollments uint u0)
(define-data-var total-data-points uint u0)

;; data maps

;; Course information
(define-map courses
  { course-id: uint }
  {
    course-name: (string-ascii 100),
    creator: principal,
    total-modules: uint,
    created-at: uint,
    active: bool
  }
)

;; Student enrollment tracking
(define-map enrollments
  { student: principal, course-id: uint }
  {
    enrolled-at: uint,
    initial-commitment-hours: uint,
    peak-engagement-score: uint,
    current-engagement-score: uint,
    total-time-spent: uint,
    modules-completed: uint,
    last-active: uint
  }
)

;; Engagement data points over time
(define-map engagement-history
  { student: principal, course-id: uint, data-point-id: uint }
  {
    timestamp: uint,
    engagement-score: uint,
    video-completion-percentage: uint,
    time-spent-minutes: uint,
    module-number: uint
  }
)

;; Attention metrics per student per course
(define-map attention-metrics
  { student: principal, course-id: uint }
  {
    peak-attention-timestamp: uint,
    decay-rate: uint,
    critical-dropoff-module: uint,
    average-session-duration: uint,
    total-sessions: uint
  }
)

;; Data point counter per student per course
(define-map data-point-counters
  { student: principal, course-id: uint }
  { count: uint }
)

;; public functions

;; Create a new course
(define-public (create-course (course-name (string-ascii 100)) (total-modules uint))
  (let
    (
      (course-id (+ (var-get total-courses) u1))
      (current-height stacks-block-height)
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set courses
      { course-id: course-id }
      {
        course-name: course-name,
        creator: tx-sender,
        total-modules: total-modules,
        created-at: current-height,
        active: true
      }
    )
    (var-set total-courses course-id)
    (ok course-id)
  )
)

;; Enroll a student in a course
(define-public (enroll-in-course (course-id uint) (commitment-hours uint))
  (let
    (
      (current-height stacks-block-height)
      (course (unwrap! (map-get? courses { course-id: course-id }) err-course-not-found))
    )
    (asserts! (get active course) err-course-not-found)
    (asserts! (is-none (map-get? enrollments { student: tx-sender, course-id: course-id })) err-already-enrolled)
    
    (map-set enrollments
      { student: tx-sender, course-id: course-id }
      {
        enrolled-at: current-height,
        initial-commitment-hours: commitment-hours,
        peak-engagement-score: u0,
        current-engagement-score: u100,
        total-time-spent: u0,
        modules-completed: u0,
        last-active: current-height
      }
    )
    
    (map-set data-point-counters
      { student: tx-sender, course-id: course-id }
      { count: u0 }
    )
    
    (var-set total-enrollments (+ (var-get total-enrollments) u1))
    (ok true)
  )
)

;; Record engagement data point
(define-public (record-engagement 
    (course-id uint) 
    (engagement-score uint) 
    (video-completion uint) 
    (time-spent uint)
    (module-num uint))
  (let
    (
      (enrollment (unwrap! (map-get? enrollments { student: tx-sender, course-id: course-id }) err-not-enrolled))
      (counter (unwrap! (map-get? data-point-counters { student: tx-sender, course-id: course-id }) err-not-enrolled))
      (data-point-id (+ (get count counter) u1))
      (current-height stacks-block-height)
      (new-peak (if (> engagement-score (get peak-engagement-score enrollment)) 
                    engagement-score 
                    (get peak-engagement-score enrollment)))
    )
    (asserts! (<= engagement-score max-engagement-score) err-invalid-score)
    (asserts! (<= video-completion u100) err-invalid-percentage)
    
    ;; Record the data point
    (map-set engagement-history
      { student: tx-sender, course-id: course-id, data-point-id: data-point-id }
      {
        timestamp: current-height,
        engagement-score: engagement-score,
        video-completion-percentage: video-completion,
        time-spent-minutes: time-spent,
        module-number: module-num
      }
    )
    
    ;; Update enrollment metrics
    (map-set enrollments
      { student: tx-sender, course-id: course-id }
      (merge enrollment {
        peak-engagement-score: new-peak,
        current-engagement-score: engagement-score,
        total-time-spent: (+ (get total-time-spent enrollment) time-spent),
        last-active: current-height
      })
    )
    
    ;; Update counter
    (map-set data-point-counters
      { student: tx-sender, course-id: course-id }
      { count: data-point-id }
    )
    
    (var-set total-data-points (+ (var-get total-data-points) u1))
    (ok data-point-id)
  )
)

;; Update attention metrics
(define-public (update-attention-metrics 
    (course-id uint)
    (decay-rate uint)
    (critical-module uint)
    (avg-session uint))
  (let
    (
      (enrollment (unwrap! (map-get? enrollments { student: tx-sender, course-id: course-id }) err-not-enrolled))
      (existing-metrics (map-get? attention-metrics { student: tx-sender, course-id: course-id }))
      (sessions (default-to u1 (get total-sessions existing-metrics)))
    )
    (map-set attention-metrics
      { student: tx-sender, course-id: course-id }
      {
        peak-attention-timestamp: (get enrolled-at enrollment),
        decay-rate: decay-rate,
        critical-dropoff-module: critical-module,
        average-session-duration: avg-session,
        total-sessions: (+ sessions u1)
      }
    )
    (ok true)
  )
)

;; Mark module as completed
(define-public (complete-module (course-id uint))
  (let
    (
      (enrollment (unwrap! (map-get? enrollments { student: tx-sender, course-id: course-id }) err-not-enrolled))
    )
    (map-set enrollments
      { student: tx-sender, course-id: course-id }
      (merge enrollment {
        modules-completed: (+ (get modules-completed enrollment) u1)
      })
    )
    (ok true)
  )
)

;; read only functions

;; Get course details
(define-read-only (get-course (course-id uint))
  (map-get? courses { course-id: course-id })
)

;; Get enrollment details
(define-read-only (get-enrollment (student principal) (course-id uint))
  (map-get? enrollments { student: student, course-id: course-id })
)

;; Get engagement data point
(define-read-only (get-engagement-data (student principal) (course-id uint) (data-point-id uint))
  (map-get? engagement-history { student: student, course-id: course-id, data-point-id: data-point-id })
)

;; Get attention metrics
(define-read-only (get-attention-metrics (student principal) (course-id uint))
  (map-get? attention-metrics { student: student, course-id: course-id })
)

;; Get total data points for a student in a course
(define-read-only (get-data-point-count (student principal) (course-id uint))
  (default-to u0 (get count (map-get? data-point-counters { student: student, course-id: course-id })))
)

;; Calculate enthusiasm decay percentage
(define-read-only (calculate-decay (student principal) (course-id uint))
  (let
    (
      (enrollment (map-get? enrollments { student: student, course-id: course-id }))
    )
    (match enrollment
      enrollment-data
        (let
          (
            (peak (get peak-engagement-score enrollment-data))
            (current (get current-engagement-score enrollment-data))
          )
          (if (> peak u0)
            (ok (/ (* (- peak current) u100) peak))
            (ok u0)
          )
        )
      err-not-enrolled
    )
  )
)

;; Get platform statistics
(define-read-only (get-platform-stats)
  (ok {
    total-courses: (var-get total-courses),
    total-enrollments: (var-get total-enrollments),
    total-data-points: (var-get total-data-points)
  })
)

