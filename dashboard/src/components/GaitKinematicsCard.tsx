import React from 'react';
import { GaitKinematics } from '../types';
import { Gauge, Footprints, Clock, Compass, Layers, CheckCircle } from 'lucide-react';

interface Props {
  kinematics?: GaitKinematics;
}

export const GaitKinematicsCard: React.FC<Props> = ({ kinematics }) => {
  if (!kinematics) {
    return (
      <div className="glass-panel" style={{ padding: '24px', textAlign: 'center' }}>
        <p style={{ color: 'var(--text-muted)' }}>No kinematic telemetry available.</p>
      </div>
    );
  }

  const isSymmetric = kinematics.symmetry_index >= 0.85;

  return (
    <div className="glass-panel" style={{ padding: '24px' }}>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '20px' }}>
        <div>
          <h3 style={{ fontSize: '1.1rem', fontWeight: 700, display: 'flex', alignItems: 'center', gap: '8px' }}>
            <Footprints size={20} color="var(--primary)" />
            <span>Extracted Gait Kinematics</span>
          </h3>
          <p style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>
            MediaPipe Pose Lite / MoveNet Edge Inference · ArUco Marker #{kinematics.aruco_marker_id} Calibrated
          </p>
        </div>
        <div style={{ display: 'flex', gap: '10px' }}>
          <span
            style={{
              fontSize: '0.75rem',
              fontFamily: 'var(--font-mono)',
              padding: '4px 10px',
              borderRadius: '6px',
              backgroundColor: 'rgba(6, 182, 212, 0.15)',
              color: 'var(--accent-cyan)',
              border: '1px solid rgba(6, 182, 212, 0.3)',
            }}
          >
            Scale: {(kinematics.pixel_to_meter_scale * 100).toFixed(2)} cm/px
          </span>
          <span
            style={{
              fontSize: '0.75rem',
              fontFamily: 'var(--font-mono)',
              padding: '4px 10px',
              borderRadius: '6px',
              backgroundColor: 'rgba(16, 185, 129, 0.15)',
              color: 'var(--primary)',
              border: '1px solid rgba(16, 185, 129, 0.3)',
            }}
          >
            {kinematics.fps_recorded} FPS (0 Drops)
          </span>
        </div>
      </div>

      {/* Grid of Key Kinematic Metrics */}
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))',
          gap: '14px',
          marginBottom: '20px',
        }}
      >
        {/* Stride Length */}
        <div style={{ backgroundColor: 'var(--bg-surface-elevated)', padding: '14px', borderRadius: '10px' }}>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', marginBottom: '4px' }}>
            Stride Length
          </div>
          <div style={{ fontSize: '1.4rem', fontWeight: 800, color: 'var(--text-main)', fontFamily: 'var(--font-mono)' }}>
            {kinematics.stride_length_cm.toFixed(1)}{' '}
            <span style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>cm</span>
          </div>
          <div style={{ fontSize: '0.7rem', color: kinematics.stride_length_cm < 100 ? 'var(--risk-mod-text)' : 'var(--risk-low-text)', marginTop: '4px' }}>
            {kinematics.stride_length_cm < 100 ? 'Reduced Stride (OA Indicator)' : 'Normal Stride Baseline'}
          </div>
        </div>

        {/* Cadence */}
        <div style={{ backgroundColor: 'var(--bg-surface-elevated)', padding: '14px', borderRadius: '10px' }}>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', marginBottom: '4px' }}>
            Cadence
          </div>
          <div style={{ fontSize: '1.4rem', fontWeight: 800, color: 'var(--text-main)', fontFamily: 'var(--font-mono)' }}>
            {kinematics.cadence_steps_min.toFixed(0)}{' '}
            <span style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>steps/min</span>
          </div>
          <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)', marginTop: '4px' }}>
            Normal: 100-120 steps/min
          </div>
        </div>

        {/* Walking Velocity */}
        <div style={{ backgroundColor: 'var(--bg-surface-elevated)', padding: '14px', borderRadius: '10px' }}>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', marginBottom: '4px' }}>
            Walking Velocity
          </div>
          <div style={{ fontSize: '1.4rem', fontWeight: 800, color: 'var(--text-main)', fontFamily: 'var(--font-mono)' }}>
            {kinematics.walking_velocity_mps.toFixed(2)}{' '}
            <span style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>m/s</span>
          </div>
          <div style={{ fontSize: '0.7rem', color: kinematics.walking_velocity_mps < 1.0 ? 'var(--risk-mod-text)' : 'var(--risk-low-text)', marginTop: '4px' }}>
            {kinematics.walking_velocity_mps < 1.0 ? 'Antalgic Slow Velocity' : 'Functional Gait Speed'}
          </div>
        </div>

        {/* Gait Symmetry Index */}
        <div style={{ backgroundColor: 'var(--bg-surface-elevated)', padding: '14px', borderRadius: '10px' }}>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', marginBottom: '4px' }}>
            Symmetry Index
          </div>
          <div style={{ fontSize: '1.4rem', fontWeight: 800, color: isSymmetric ? 'var(--risk-low-text)' : 'var(--risk-high-text)', fontFamily: 'var(--font-mono)' }}>
            {(kinematics.symmetry_index * 100).toFixed(0)}%
          </div>
          <div style={{ fontSize: '0.7rem', color: isSymmetric ? 'var(--risk-low-text)' : 'var(--risk-high-text)', marginTop: '4px' }}>
            {isSymmetric ? 'Symmetric Stride Phase' : 'Asymmetric Limp Detected'}
          </div>
        </div>
      </div>

      {/* Knee Range of Motion Comparison (Left vs Right) */}
      <div
        style={{
          backgroundColor: 'var(--bg-surface)',
          padding: '16px',
          borderRadius: '12px',
          border: '1px solid var(--border)',
        }}
      >
        <div style={{ fontSize: '0.85rem', fontWeight: 700, marginBottom: '12px', display: 'flex', alignItems: 'center', gap: '6px' }}>
          <Compass size={16} color="var(--accent-cyan)" />
          <span>Lower-Limb Angular Kinematics (Hip-Knee-Ankle ROM)</span>
        </div>

        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '20px' }}>
          {/* Left Knee */}
          <div>
            <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.75rem', marginBottom: '6px' }}>
              <span style={{ color: 'var(--text-secondary)' }}>Left Knee Flexion ROM</span>
              <span style={{ fontWeight: 700, fontFamily: 'var(--font-mono)' }}>{kinematics.left_knee_flexion_rom_deg.toFixed(1)}°</span>
            </div>
            <div style={{ width: '100%', height: '8px', backgroundColor: 'var(--bg-surface-subtle)', borderRadius: '4px', overflow: 'hidden' }}>
              <div
                style={{
                  width: `${Math.min(100, (kinematics.left_knee_flexion_rom_deg / 65) * 100)}%`,
                  height: '100%',
                  backgroundColor: kinematics.left_knee_flexion_rom_deg < 48 ? 'var(--risk-high-border)' : 'var(--primary)',
                  borderRadius: '4px',
                }}
              />
            </div>
            <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)', marginTop: '4px' }}>
              Extension: {kinematics.left_knee_extension_deg.toFixed(1)}° (Ref: 0-5°)
            </div>
          </div>

          {/* Right Knee */}
          <div>
            <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.75rem', marginBottom: '6px' }}>
              <span style={{ color: 'var(--text-secondary)' }}>Right Knee Flexion ROM</span>
              <span style={{ fontWeight: 700, fontFamily: 'var(--font-mono)' }}>{kinematics.right_knee_flexion_rom_deg.toFixed(1)}°</span>
            </div>
            <div style={{ width: '100%', height: '8px', backgroundColor: 'var(--bg-surface-subtle)', borderRadius: '4px', overflow: 'hidden' }}>
              <div
                style={{
                  width: `${Math.min(100, (kinematics.right_knee_flexion_rom_deg / 65) * 100)}%`,
                  height: '100%',
                  backgroundColor: kinematics.right_knee_flexion_rom_deg < 48 ? 'var(--risk-high-border)' : 'var(--primary)',
                  borderRadius: '4px',
                }}
              />
            </div>
            <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)', marginTop: '4px' }}>
              Extension: {kinematics.right_knee_extension_deg.toFixed(1)}° (Ref: 0-5°)
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
