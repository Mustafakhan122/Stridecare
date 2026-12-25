import React, { useState } from 'react';
import { QrCode, Maximize2, Check, RefreshCw, AlertCircle, Info } from 'lucide-react';

export const ArUcoCalibrationLab: React.FC = () => {
  const [markerSizeCm, setMarkerSizeCm] = useState<number>(15.0);
  const [pixelSidePx, setPixelSidePx] = useState<number>(182.5);
  const [cameraAngleDeg, setCameraAngleDeg] = useState<number>(25.0);

  // Math equations
  const scaleCmPerPixel = markerSizeCm / pixelSidePx;
  const scaleMetersPerPixel = scaleCmPerPixel / 100.0;
  const perspectiveCorrectionFactor = 1.0 / Math.cos((cameraAngleDeg * Math.PI) / 180);
  const correctedScale = scaleCmPerPixel * perspectiveCorrectionFactor;

  return (
    <div className="glass-panel" style={{ padding: '28px' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: '12px', marginBottom: '20px' }}>
        <div
          style={{
            width: '42px',
            height: '42px',
            borderRadius: '10px',
            backgroundColor: 'rgba(6, 182, 212, 0.2)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            border: '1px solid rgba(6, 182, 212, 0.4)',
          }}
        >
          <QrCode size={24} color="var(--accent-cyan)" />
        </div>
        <div>
          <h2 style={{ fontSize: '1.25rem', fontWeight: 800 }}>ArUco Marker Floor Calibration Engine</h2>
          <p style={{ fontSize: '0.8rem', color: 'var(--text-secondary)' }}>
            Real-world metric translation (cm/meters) from 2D pixel coordinates via OpenCV ArUco Dictionary 4×4_50
          </p>
        </div>
      </div>

      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '24px' }}>
        {/* Interactive Math Simulator Controls */}
        <div style={{ backgroundColor: 'var(--bg-surface-elevated)', padding: '20px', borderRadius: '14px' }}>
          <h4 style={{ fontSize: '0.95rem', fontWeight: 700, marginBottom: '16px' }}>
            Calibration Calibration Parameters
          </h4>

          <div style={{ marginBottom: '16px' }}>
            <label style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.8rem', color: 'var(--text-secondary)', marginBottom: '6px' }}>
              <span>ArUco Target Marker Size</span>
              <span style={{ fontWeight: 700, color: 'var(--text-main)', fontFamily: 'var(--font-mono)' }}>
                {markerSizeCm.toFixed(1)} cm
              </span>
            </label>
            <input
              type="range"
              min="10"
              max="30"
              step="0.5"
              value={markerSizeCm}
              onChange={(e) => setMarkerSizeCm(parseFloat(e.target.value))}
              style={{ width: '100%', accentColor: 'var(--accent-cyan)' }}
            />
          </div>

          <div style={{ marginBottom: '16px' }}>
            <label style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.8rem', color: 'var(--text-secondary)', marginBottom: '6px' }}>
              <span>Detected Side in Camera Frame</span>
              <span style={{ fontWeight: 700, color: 'var(--text-main)', fontFamily: 'var(--font-mono)' }}>
                {pixelSidePx.toFixed(1)} px
              </span>
            </label>
            <input
              type="range"
              min="80"
              max="400"
              step="2.5"
              value={pixelSidePx}
              onChange={(e) => setPixelSidePx(parseFloat(e.target.value))}
              style={{ width: '100%', accentColor: 'var(--accent-cyan)' }}
            />
          </div>

          <div style={{ marginBottom: '20px' }}>
            <label style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.8rem', color: 'var(--text-secondary)', marginBottom: '6px' }}>
              <span>Smartphone Tripod Angle (Pitch)</span>
              <span style={{ fontWeight: 700, color: 'var(--text-main)', fontFamily: 'var(--font-mono)' }}>
                {cameraAngleDeg.toFixed(0)}°
              </span>
            </label>
            <input
              type="range"
              min="0"
              max="45"
              step="1"
              value={cameraAngleDeg}
              onChange={(e) => setCameraAngleDeg(parseFloat(e.target.value))}
              style={{ width: '100%', accentColor: 'var(--accent-cyan)' }}
            />
          </div>

          {/* Computed Real World Scales */}
          <div
            style={{
              padding: '16px',
              backgroundColor: 'var(--bg-primary)',
              borderRadius: '10px',
              border: '1px solid var(--border)',
            }}
          >
            <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', marginBottom: '4px' }}>
              Computed Scaling Factor
            </div>
            <div style={{ fontSize: '1.6rem', fontWeight: 800, color: 'var(--accent-cyan)', fontFamily: 'var(--font-mono)' }}>
              {(correctedScale * 100).toFixed(3)}{' '}
              <span style={{ fontSize: '0.85rem', color: 'var(--text-muted)' }}>mm / pixel</span>
            </div>
            <div style={{ fontSize: '0.75rem', color: 'var(--primary)', marginTop: '6px', display: 'flex', alignItems: 'center', gap: '6px' }}>
              <Check size={14} />
              <span>Calibrated: 100 pixels in frame = {(correctedScale).toFixed(2)} cm real ground travel</span>
            </div>
          </div>
        </div>

        {/* ArUco Calibration Geometry Diagram & Instructions */}
        <div style={{ backgroundColor: 'var(--bg-surface-elevated)', padding: '20px', borderRadius: '14px' }}>
          <h4 style={{ fontSize: '0.95rem', fontWeight: 700, marginBottom: '14px' }}>
            Rural Camp Field Setup Protocol
          </h4>

          {/* ArUco Marker Graphic Visual */}
          <div
            style={{
              height: '140px',
              borderRadius: '10px',
              backgroundColor: '#050b14',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              position: 'relative',
              overflow: 'hidden',
              border: '1px dashed rgba(6, 182, 212, 0.4)',
              marginBottom: '16px',
            }}
          >
            {/* ArUco square representation */}
            <div
              style={{
                width: '90px',
                height: '90px',
                backgroundColor: '#ffffff',
                display: 'grid',
                gridTemplateColumns: 'repeat(4, 1fr)',
                padding: '10px',
                gap: '4px',
                boxShadow: '0 0 20px rgba(6, 182, 212, 0.3)',
              }}
            >
              <div style={{ backgroundColor: '#000000' }} />
              <div style={{ backgroundColor: '#ffffff' }} />
              <div style={{ backgroundColor: '#000000' }} />
              <div style={{ backgroundColor: '#000000' }} />
              <div style={{ backgroundColor: '#000000' }} />
              <div style={{ backgroundColor: '#000000' }} />
              <div style={{ backgroundColor: '#ffffff' }} />
              <div style={{ backgroundColor: '#000000' }} />
              <div style={{ backgroundColor: '#ffffff' }} />
              <div style={{ backgroundColor: '#000000' }} />
              <div style={{ backgroundColor: '#000000' }} />
              <div style={{ backgroundColor: '#ffffff' }} />
              <div style={{ backgroundColor: '#000000' }} />
              <div style={{ backgroundColor: '#000000' }} />
              <div style={{ backgroundColor: '#ffffff' }} />
              <div style={{ backgroundColor: '#000000' }} />
            </div>

            <div
              style={{
                position: 'absolute',
                bottom: '8px',
                fontSize: '0.7rem',
                color: 'var(--accent-cyan)',
                fontFamily: 'var(--font-mono)',
              }}
            >
              ArUco Dict: DICT_4X4_50 [Marker #4]
            </div>
          </div>

          <ul style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', paddingLeft: '18px', display: 'flex', flexDirection: 'column', gap: '8px' }}>
            <li>Place printed laminated ArUco marker flat on the 5-meter walking track center.</li>
            <li>Camera placed horizontally at knee height (0.8m - 1.0m) on a budget tripod.</li>
            <li>MediaPipe/MoveNet detects lower limbs while OpenCV extracts ArUco corners in frame 1.</li>
            <li>Calculates stride length, step length, velocity, and stance time in SI units.</li>
          </ul>
        </div>
      </div>
    </div>
  );
};
