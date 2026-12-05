;nyquist plug-in
;version 4
;type process
;name "De-reverb"
;action "Removing reverberation..."
;author "ZCode"
;copyright "Released under the MIT License"
;preview linear
;control amount "Dereverb amount" real "%" 60 0 100
;control rel-fast "Direct release" real "ms" 50 5 200
;control rel-slow "Reverb decay" real "ms" 500 50 5000
;control attack "Attack" real "ms" 5 1 50
;control floor "Floor" real "dB" -60 -90 -20

;; ============================================================
;;  De-reverb  —  dual envelope-follower tail suppressor
;; ============================================================
;;
;; Principle
;; ---------
;; Two envelope followers track the rectified signal:
;;   * "fast"  (short release ~ rel-fast)  -> rides the direct sound
;;   * "slow"  (long release  ~ rel-slow)  -> rides the direct sound
;;                                            AND the reverberant tail
;; Both share the same short attack, so during sustained direct sound
;; they sit at the same level and the ratio fast/slow ~= 1 (no change).
;; When the direct sound stops, the fast envelope drops back to the
;; floor within a few tens of ms while the slow envelope keeps decaying
;; through the tail, so the ratio drops towards 0 and the tail is
;; attenuated. The attenuation window lasts roughly rel-slow, which is
;; why that parameter is labelled "Reverb decay": set it to match (or
;; slightly exceed) the actual reverberation time of the material.
;;
;; The analysis path is high-passed at 80 Hz so sub-bass and DC do not
;; skew the envelope. The computed gain is applied to the ORIGINAL
;; (un-filtered) signal so the low end of the programme material is kept.
;;
;; Limitations (inherent to envelope-based dereverb)
;; -------------------------------------------------
;;   * Highly dynamic material (loud note followed by a quiet one) may
;;     "pump": lower  amount  or shorten  rel-slow  if you hear this.
;;   * This is NOT an inverse-convolution dereverb; it cannot recover
;;     detail buried inside a long reverb tail. It shortens / suppresses
;;     the tail, which is what most commercial "dereverb" tools do.
;; ============================================================

(defun process-channel (sig amount attack-s rel-fast-s rel-slow-s floor-lin lookahead-s)
  (let* ((sig-an (hp sig 80.0))                                   ; analysis: rumble removed
         (abs-sig (s-abs sig-an))
         (e-fast (follow abs-sig floor-lin attack-s rel-fast-s lookahead-s))
         (e-slow (follow abs-sig floor-lin attack-s rel-slow-s lookahead-s))
         (e-slow-safe (s-max e-slow floor-lin))                   ; avoid /0
         (ratio (s-min 1.0 (mult e-fast (recip e-slow-safe))))    ; fast/slow, <=1
         (amount-eff (* 0.95 (/ amount 100.0)))                   ; cap: gain never hits 0
         (gain (diff 1.0 (mult amount-eff (diff 1.0 ratio))))
         (out (mult sig gain)))
    out))

(defun dereverb (sig amount rel-fast rel-slow attack floor-dB)
  (let* ((floor-lin (db-to-linear floor-dB))
         (attack-s  (/ attack 1000.0))
         (rel-fast-s (/ rel-fast 1000.0))
         (rel-slow-s (/ rel-slow 1000.0))
         (lookahead-s attack-s))
    (if (arrayp sig)
        (vector (process-channel (aref sig 0) amount attack-s rel-fast-s rel-slow-s floor-lin lookahead-s)
                (process-channel (aref sig 1) amount attack-s rel-fast-s rel-slow-s floor-lin lookahead-s))
        (process-channel sig amount attack-s rel-fast-s rel-slow-s floor-lin lookahead-s))))

(dereverb *TRACK* amount rel-fast rel-slow attack floor)
