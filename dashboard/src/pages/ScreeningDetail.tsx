import React from 'react';
import { PatientScreening, RiskLevel } from '../types';
import { RiskBadge } from '../components/RiskBadge';
import { GaitKinematicsCard } from '../components/GaitKinematicsCard';
import {
  ArrowLeft,
  Printer,
  Share2,
  AlertTriangle,
  Leaf,
  Dumbbell,
  ShieldAlert,
  Info,
  CheckCircle2,
  Calendar,
} from 'lucide-react';

interface Props {
  screening: PatientScreening;
  onBack: () => void;
}

export const ScreeningDetail: React.FC<Props> = ({ screening, onBack }) => {
  const risk = screening.risk;
  const nutrition = screening.nutrition;
  const kinematics = screening.kinematics;

  const handlePrint = () => {
    window.print();
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
      {/* Top Action Bar */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <button
          onClick={onBack}
          style={{
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            backgroundColor: 'var(--bg-surface-elevated)',
            color: 'var(--text-main)',
            padding: '8px 16px',
            borderRadius: '8px',
            fontWeight: 600,
            fontSize: '0.85rem',
          }}
        >
          <ArrowLeft size={16} />
          <span>Back to Roster</span>
        </button>

        <div style={{ display: 'flex', gap: '10px' }}>
          <button
            onClick={handlePrint}
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '6px',
              backgroundColor: 'var(--bg-surface-elevated)',
              color: 'var(--text-main)',
              padding: '8px 14px',
              borderRadius: '8px',
              fontSize: '0.8rem',
              fontWeight: 600,
            }}
          >
            <Printer size={15} />
            <span>Export Clinical PDF</span>
          </button>
        </div>
      </div>

      {/* Patient Profile & Risk Index Header */}
      <div
        className="glass-panel"
        style={{
          padding: '24px',
          display: 'grid',
          gridTemplateColumns: '1.2fr 1fr',
          gap: '24px',
          alignItems: 'center',
        }}
      >
        <div>
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '8px' }}>
            <span style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Anonymized ID:</span>
            <span style={{ fontFamily: 'var(--font-mono)', fontWeight: 700, color: 'var(--accent-cyan)' }}>
              {screening.patient_id_hash}
            </span>
            <RiskBadge risk={(risk?.risk_index || 'low') as RiskLevel} confidence={risk?.confidence_score} />
          </div>

          <h2 style={{ fontSize: '1.4rem', fontWeight: 800, marginBottom: '6px' }}>
            {screening.primary_occupation} · {screening.age} Years Old
          </h2>
          <p style={{ fontSize: '0.85rem', color: 'var(--text-secondary)' }}>
            Terrain: <strong style={{ color: 'var(--text-main)' }}>{screening.terrain_exposure}</strong> ·{' '}
            Walking: <strong style={{ color: 'var(--text-main)' }}>{screening.daily_walking_hours} hrs/day</strong> ·{' '}
            Experience: <strong style={{ color: 'var(--text-main)' }}>{screening.years_in_occupation} years</strong>
          </p>

          <div style={{ display: 'flex', gap: '16px', marginTop: '16px' }}>
            <div style={{ fontSize: '0.8rem' }}>
              <span style={{ color: 'var(--text-muted)' }}>BMI: </span>
              <strong style={{ fontFamily: 'var(--font-mono)' }}>{screening.bmi.toFixed(1)} kg/m²</strong>
            </div>
            <div style={{ fontSize: '0.8rem' }}>
              <span style={{ color: 'var(--text-muted)' }}>WOMAC Pain: </span>
              <strong style={{ fontFamily: 'var(--font-mono)', color: 'var(--risk-mod-text)' }}>
                {screening.womac_pain_score} / 10
              </strong>
            </div>
            <div style={{ fontSize: '0.8rem' }}>
              <span style={{ color: 'var(--text-muted)' }}>Function Score: </span>
              <strong style={{ fontFamily: 'var(--font-mono)' }}>{screening.womac_function_score} / 10</strong>
            </div>
          </div>
        </div>

        {/* Feature Fusion Breakdown Box */}
        <div
          style={{
            backgroundColor: 'var(--bg-surface-elevated)',
            padding: '18px',
            borderRadius: '14px',
            border: '1px solid var(--border)',
          }}
        >
          <div style={{ fontSize: '0.8rem', fontWeight: 700, color: 'var(--accent-cyan)', marginBottom: '8px' }}>
            Multi-Modal Feature Fusion Score
          </div>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline', marginBottom: '10px' }}>
            <span style={{ fontSize: '1.8rem', fontWeight: 800, fontFamily: 'var(--font-mono)' }}>
              {risk?.composite_score.toFixed(1) || '0.0'}{' '}
              <span style={{ fontSize: '0.85rem', color: 'var(--text-muted)' }}>/ 100</span>
            </span>
            <span
              style={{
                fontSize: '0.75rem',
                backgroundColor: 'rgba(245, 158, 11, 0.15)',
                color: 'var(--risk-mod-text)',
                padding: '3px 8px',
                borderRadius: '6px',
                fontWeight: 600,
              }}
            >
              Occupational Multiplier: {risk?.occupational_multiplier_applied || 1.0}×
            </span>
          </div>

          <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', lineHeight: 1.4 }}>
            {risk?.clinical_summary || 'Local edge AI multi-modal inference complete.'}
          </div>

          {/* Biomechanical Warning Flags */}
          {risk?.biomechanical_flags && risk.biomechanical_flags.length > 0 && (
            <div style={{ marginTop: '12px', display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
              {risk.biomechanical_flags.map((flag, idx) => (
                <span
                  key={idx}
                  style={{
                    fontSize: '0.7rem',
                    backgroundColor: 'rgba(239, 68, 68, 0.15)',
                    color: 'var(--risk-high-text)',
                    border: '1px solid rgba(239, 68, 68, 0.3)',
                    padding: '2px 8px',
                    borderRadius: '4px',
                    fontWeight: 600,
                  }}
                >
                  ⚠ {flag}
                </span>
              ))}
            </div>
          )}
        </div>
      </div>

      {/* Gait Kinematics Card */}
      <GaitKinematicsCard kinematics={kinematics} />

      {/* Actionable Guidance: Localized Nutrition & Physical Therapy */}
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '20px' }}>
        {/* Anti-Inflammatory Localized Nutrition */}
        <div className="glass-panel" style={{ padding: '24px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '16px' }}>
            <Leaf size={20} color="var(--primary)" />
            <h3 style={{ fontSize: '1.05rem', fontWeight: 700 }}>
              NER Anti-Inflammatory Nutrition Rx
            </h3>
          </div>

          {nutrition ? (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
              <div style={{ backgroundColor: 'var(--bg-surface-elevated)', padding: '14px', borderRadius: '10px' }}>
                <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Lakadong Turmeric (High Curcumin 7-9%)</div>
                <div style={{ fontSize: '1.1rem', fontWeight: 700, color: 'var(--primary)', marginTop: '2px' }}>
                  {nutrition.lakadong_turmeric_dosage_daily_mg} mg / day
                </div>
                <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', marginTop: '4px' }}>
                  Combine with black pepper (piperine) in warm local cow/plant milk for enhanced joint absorption.
                </div>
              </div>

              {nutrition.centella_asiatica_manimuni_rx && (
                <div style={{ backgroundColor: 'var(--bg-surface-elevated)', padding: '14px', borderRadius: '10px' }}>
                  <div style={{ fontSize: '0.8rem', color: 'var(--text-muted)' }}>Regional Botanical (Manimuni / Thankuni)</div>
                  <div style={{ fontSize: '0.9rem', fontWeight: 600, color: 'var(--accent-cyan)', marginTop: '2px' }}>
                    {nutrition.centella_asiatica_manimuni_rx}
                  </div>
                </div>
              )}

              <div>
                <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginBottom: '6px' }}>
                  Recommended Local Anti-Inflammatory Foods
                </div>
                <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
                  {nutrition.foods_to_increase.map((food, i) => (
                    <span
                      key={i}
                      style={{
                        fontSize: '0.75rem',
                        backgroundColor: 'rgba(16, 185, 129, 0.15)',
                        color: 'var(--primary)',
                        padding: '3px 10px',
                        borderRadius: '6px',
                      }}
                    >
                      ✓ {food}
                    </span>
                  ))}
                </div>
              </div>
            </div>
          ) : (
            <p style={{ color: 'var(--text-muted)' }}>No nutrition regimen assigned.</p>
          )}
        </div>

        {/* Knee Joint Physical Therapy & Ergonomics */}
        <div className="glass-panel" style={{ padding: '24px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '16px' }}>
            <Dumbbell size={20} color="var(--accent-cyan)" />
            <h3 style={{ fontSize: '1.05rem', fontWeight: 700 }}>
              Targeted Knee Physical Therapy
            </h3>
          </div>

          {nutrition?.targeted_knee_exercises ? (
            <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
              {nutrition.targeted_knee_exercises.map((ex, i) => (
                <div
                  key={i}
                  style={{
                    backgroundColor: 'var(--bg-surface-elevated)',
                    padding: '12px 14px',
                    borderRadius: '10px',
                    border: '1px solid var(--border)',
                  }}
                >
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '4px' }}>
                    <div style={{ fontSize: '0.9rem', fontWeight: 700, color: 'var(--text-main)' }}>{ex.name}</div>
                    <span
                      style={{
                        fontSize: '0.7rem',
                        color: 'var(--accent-cyan)',
                        backgroundColor: 'rgba(6, 182, 212, 0.1)',
                        padding: '2px 6px',
                        borderRadius: '4px',
                      }}
                    >
                      {ex.target_area}
                    </span>
                  </div>
                  <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', marginBottom: '6px' }}>
                    {ex.description}
                  </div>
                  <div style={{ fontSize: '0.7rem', color: 'var(--primary)', fontWeight: 600 }}>
                    {ex.repetitions} · {ex.frequency}
                  </div>
                </div>
              ))}
            </div>
          ) : (
            <p style={{ color: 'var(--text-muted)' }}>Standard isometric quad sets recommended.</p>
          )}
        </div>
      </div>

      {/* Non-Invasive Diagnostic Disclaimer Alert */}
      <div
        style={{
          padding: '16px 20px',
          borderRadius: '12px',
          backgroundColor: 'rgba(59, 130, 246, 0.1)',
          border: '1px solid rgba(59, 130, 246, 0.3)',
          display: 'flex',
          alignItems: 'flex-start',
          gap: '12px',
        }}
      >
        <Info size={20} color="var(--accent-blue)" style={{ flexShrink: 0, marginTop: '2px' }} />
        <div>
          <div style={{ fontSize: '0.85rem', fontWeight: 700, color: 'var(--accent-blue)' }}>
            Clinical Safety & Diagnostic Disclaimer
          </div>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', marginTop: '2px' }}>
            StrideCare is an edge-AI assisted tele-triage and risk detection system designed for rural ASHA health camps.
            It does not replace diagnostic radiography (Kellgren-Lawrence grading) or definitive orthopedic clinical examination.
            Patients with High Risk or acute antalgic gait should be referred to the nearest District Hospital.
          </div>
        </div>
      </div>
    </div>
  );
};
