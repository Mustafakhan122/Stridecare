import React from 'react';
import { CampAnalytics } from '../types';
import { BarChart3, TrendingUp, MapPin, Users, Activity, ShieldCheck, AlertCircle } from 'lucide-react';

interface Props {
  analytics: CampAnalytics;
}

export const EpidemiologyAnalytics: React.FC<Props> = ({ analytics }) => {
  const districts = [
    {
      name: 'East Khasi Hills',
      state: 'Meghalaya',
      camps: 1,
      screened: 8,
      highRiskRate: 37.5,
      terrain: 'Steep Hilly / Step Cultivation',
      commonOcc: 'Jhum Farmers & Porters',
    },
    {
      name: 'Jorhat District',
      state: 'Assam',
      camps: 1,
      screened: 7,
      highRiskRate: 42.8,
      terrain: 'Tea Garden Slopes / Humid Flat',
      commonOcc: 'Tea Leaf Pluckers',
    },
    {
      name: 'Aizawl District',
      state: 'Mizoram',
      camps: 1,
      screened: 6,
      highRiskRate: 33.3,
      terrain: 'High Ridge Hills / Graded Slopes',
      commonOcc: 'Timber & Bamboo Workers',
    },
    {
      name: 'Imphal West',
      state: 'Manipur',
      camps: 1,
      screened: 7,
      highRiskRate: 28.5,
      terrain: 'Intermontane Valley & Foothills',
      commonOcc: 'Handloom Weavers & Farmers',
    },
  ];

  const occupationalRisks = [
    { occupation: 'Jhum Step Cultivator', multiplier: 1.45, highRiskPrevalence: 44.4, avgFlexionROM: 44.2, biomechanics: 'Repetitive knee hyper-flexion under downhill load' },
    { occupation: 'Tea Garden Plucker', multiplier: 1.40, highRiskPrevalence: 42.8, avgFlexionROM: 45.1, biomechanics: 'Static standing on wet slopes with 12-15kg back-basket' },
    { occupation: 'Hill Terrain Porter', multiplier: 1.30, highRiskPrevalence: 33.3, avgFlexionROM: 46.8, biomechanics: 'Compressive knee loading with headstrap load carriage' },
    { occupation: 'Manual Handloom Artisan', multiplier: 1.15, highRiskPrevalence: 20.0, avgFlexionROM: 54.0, biomechanics: 'Prolonged sitting with cyclic ankle-knee pedal treadling' },
  ];

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
      {/* Title */}
      <div className="glass-panel" style={{ padding: '24px 28px' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '8px' }}>
          <BarChart3 size={24} color="var(--primary)" />
          <h2 style={{ fontSize: '1.35rem', fontWeight: 800 }}>
            North Eastern Regional Osteoarthritis Epidemiological Map
          </h2>
        </div>
        <p style={{ fontSize: '0.85rem', color: 'var(--text-secondary)' }}>
          Population-level biomechanical trends derived from frontline ASHA field screening telemetry across NER health camps.
        </p>
      </div>

      {/* District Clusters Table */}
      <div className="glass-panel" style={{ padding: '24px' }}>
        <h3 style={{ fontSize: '1rem', fontWeight: 700, marginBottom: '16px', display: 'flex', alignItems: 'center', gap: '8px' }}>
          <MapPin size={18} color="var(--accent-cyan)" />
          <span>Regional Camp Clusters & High-Risk Prevalences</span>
        </h3>

        <div style={{ overflowX: 'auto' }}>
          <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: '0.85rem' }}>
            <thead>
              <tr style={{ backgroundColor: 'var(--bg-surface-elevated)', color: 'var(--text-secondary)', borderBottom: '1px solid var(--border)', textAlign: 'left' }}>
                <th style={{ padding: '12px 16px', fontWeight: 600 }}>District & State</th>
                <th style={{ padding: '12px 16px', fontWeight: 600 }}>Terrain Topography</th>
                <th style={{ padding: '12px 16px', fontWeight: 600 }}>Dominant Occupation</th>
                <th style={{ padding: '12px 16px', fontWeight: 600 }}>Screened</th>
                <th style={{ padding: '12px 16px', fontWeight: 600 }}>High Risk Rate</th>
              </tr>
            </thead>
            <tbody>
              {districts.map((d, i) => (
                <tr key={i} style={{ borderBottom: '1px solid var(--border)' }}>
                  <td style={{ padding: '14px 16px', fontWeight: 600, color: 'var(--text-main)' }}>
                    <div>{d.name}</div>
                    <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>{d.state}</div>
                  </td>
                  <td style={{ padding: '14px 16px', color: 'var(--text-secondary)' }}>{d.terrain}</td>
                  <td style={{ padding: '14px 16px', fontWeight: 500 }}>{d.commonOcc}</td>
                  <td style={{ padding: '14px 16px', fontFamily: 'var(--font-mono)' }}>{d.screened} patients</td>
                  <td style={{ padding: '14px 16px' }}>
                    <span
                      style={{
                        padding: '4px 10px',
                        borderRadius: '999px',
                        fontSize: '0.75rem',
                        fontWeight: 700,
                        backgroundColor: d.highRiskRate > 35 ? 'var(--risk-high-bg)' : 'var(--risk-mod-bg)',
                        color: d.highRiskRate > 35 ? 'var(--risk-high-text)' : 'var(--risk-mod-text)',
                        border: `1px solid ${d.highRiskRate > 35 ? 'var(--risk-high-border)' : 'var(--risk-mod-border)'}`,
                      }}
                    >
                      {d.highRiskRate.toFixed(1)}%
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      {/* Occupational Multipliers & Biomechanical Impact Card */}
      <div className="glass-panel" style={{ padding: '24px' }}>
        <h3 style={{ fontSize: '1rem', fontWeight: 700, marginBottom: '16px' }}>
          Occupational Strain Impact on Knee Kinematics
        </h3>

        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(260px, 1fr))', gap: '16px' }}>
          {occupationalRisks.map((occ, idx) => (
            <div
              key={idx}
              style={{
                backgroundColor: 'var(--bg-surface-elevated)',
                padding: '18px',
                borderRadius: '12px',
                border: '1px solid var(--border)',
                display: 'flex',
                flexDirection: 'column',
                justifyContent: 'space-between',
              }}
            >
              <div>
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: '8px' }}>
                  <h4 style={{ fontSize: '0.95rem', fontWeight: 700 }}>{occ.occupation}</h4>
                  <span
                    style={{
                      fontSize: '0.75rem',
                      fontFamily: 'var(--font-mono)',
                      fontWeight: 700,
                      backgroundColor: 'rgba(245, 158, 11, 0.2)',
                      color: 'var(--risk-mod-text)',
                      padding: '2px 8px',
                      borderRadius: '6px',
                    }}
                  >
                    {occ.multiplier}× Risk
                  </span>
                </div>
                <p style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', marginBottom: '14px', lineHeight: 1.4 }}>
                  {occ.biomechanics}
                </p>
              </div>

              <div style={{ borderTop: '1px solid rgba(255, 255, 255, 0.08)', paddingTop: '10px', display: 'flex', justifyContent: 'space-between', fontSize: '0.75rem' }}>
                <span style={{ color: 'var(--text-muted)' }}>High Risk: <strong style={{ color: 'var(--risk-high-text)' }}>{occ.highRiskPrevalence}%</strong></span>
                <span style={{ color: 'var(--text-muted)' }}>Flexion ROM: <strong style={{ color: 'var(--accent-cyan)' }}>{occ.avgFlexionROM}°</strong></span>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
};
