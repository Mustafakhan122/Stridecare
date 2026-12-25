import React from 'react';
import { CampAnalytics, HealthCamp } from '../types';
import {
  Users,
  AlertCircle,
  Activity,
  Award,
  ChevronRight,
  TrendingUp,
  MapPin,
  Calendar,
  Layers,
} from 'lucide-react';

interface Props {
  analytics: CampAnalytics;
  camps: HealthCamp[];
  onSelectCamp: (id: string) => void;
  onNavigateRoster: () => void;
}

export const CampOverview: React.FC<Props> = ({
  analytics,
  camps,
  onSelectCamp,
  onNavigateRoster,
}) => {
  const totalScreened = analytics.total_screenings;
  const highRiskPct = analytics.high_risk_percentage;
  const lowCount = analytics.risk_distribution.low;
  const modCount = analytics.risk_distribution.moderate;
  const highCount = analytics.risk_distribution.high;

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '24px' }}>
      {/* Top Welcome / Header Banner */}
      <div
        className="glass-panel"
        style={{
          padding: '24px 28px',
          background: 'linear-gradient(135deg, rgba(16, 185, 129, 0.15) 0%, rgba(6, 182, 212, 0.1) 100%)',
          display: 'flex',
          justifyContent: 'space-between',
          alignItems: 'center',
        }}
      >
        <div>
          <h2 style={{ fontSize: '1.5rem', fontWeight: 800, letterSpacing: '-0.02em', marginBottom: '6px' }}>
            NER Community Tele-Triage Overview
          </h2>
          <p style={{ fontSize: '0.85rem', color: 'var(--text-secondary)' }}>
            Real-time biometric gait screenings conducted by frontline ASHA workers across Assam, Meghalaya, Mizoram & Manipur.
          </p>
        </div>
        <button
          onClick={onNavigateRoster}
          style={{
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            backgroundColor: 'var(--primary)',
            color: '#ffffff',
            padding: '10px 18px',
            borderRadius: '10px',
            fontWeight: 700,
            fontSize: '0.85rem',
            boxShadow: '0 4px 14px var(--primary-glow)',
          }}
        >
          <span>View Patient Roster</span>
          <ChevronRight size={16} />
        </button>
      </div>

      {/* Primary KPI Metric Cards */}
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(220px, 1fr))',
          gap: '16px',
        }}
      >
        {/* Total Screenings */}
        <div className="glass-panel" style={{ padding: '20px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '8px' }}>
            <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', fontWeight: 600 }}>Total Field Screenings</span>
            <Users size={18} color="var(--accent-cyan)" />
          </div>
          <div style={{ fontSize: '2rem', fontWeight: 800, fontFamily: 'var(--font-mono)' }}>
            {totalScreened}
          </div>
          <div style={{ fontSize: '0.75rem', color: 'var(--primary)', marginTop: '4px' }}>
            Across {camps.length} active NER camps
          </div>
        </div>

        {/* High Risk Rate */}
        <div className="glass-panel" style={{ padding: '20px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '8px' }}>
            <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', fontWeight: 600 }}>High OA Risk Rate</span>
            <AlertCircle size={18} color="var(--risk-high-text)" />
          </div>
          <div style={{ fontSize: '2rem', fontWeight: 800, fontFamily: 'var(--font-mono)', color: 'var(--risk-high-text)' }}>
            {highRiskPct.toFixed(1)}%
          </div>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginTop: '4px' }}>
            {highCount} patients flagged for ortho consultation
          </div>
        </div>

        {/* Average WOMAC Score */}
        <div className="glass-panel" style={{ padding: '20px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '8px' }}>
            <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', fontWeight: 600 }}>Avg WOMAC Pain Index</span>
            <Activity size={18} color="var(--risk-mod-text)" />
          </div>
          <div style={{ fontSize: '2rem', fontWeight: 800, fontFamily: 'var(--font-mono)' }}>
            {analytics.average_womac.toFixed(1)}{' '}
            <span style={{ fontSize: '1rem', color: 'var(--text-muted)' }}>/ 10</span>
          </div>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-muted)', marginTop: '4px' }}>
            Moderate baseline in hilly terrain
          </div>
        </div>

        {/* Priority Referrals */}
        <div className="glass-panel" style={{ padding: '20px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '8px' }}>
            <span style={{ fontSize: '0.8rem', color: 'var(--text-secondary)', fontWeight: 600 }}>Priority Referrals</span>
            <Award size={18} color="var(--accent-blue)" />
          </div>
          <div style={{ fontSize: '2rem', fontWeight: 800, fontFamily: 'var(--font-mono)', color: 'var(--accent-blue)' }}>
            {analytics.priority_referrals_count}
          </div>
          <div style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', marginTop: '4px' }}>
            Digitally dispatched to CHC/DH
          </div>
        </div>
      </div>

      {/* Middle Section: Risk Distribution Bar & Occupational Breakdown */}
      <div style={{ display: 'grid', gridTemplateColumns: '1.2fr 1fr', gap: '20px' }}>
        {/* Risk Distribution Card */}
        <div className="glass-panel" style={{ padding: '24px' }}>
          <h3 style={{ fontSize: '1rem', fontWeight: 700, marginBottom: '18px' }}>
            Preliminary Risk Index Distribution
          </h3>

          {/* Tri-color progress meter */}
          <div
            style={{
              width: '100%',
              height: '18px',
              backgroundColor: 'var(--bg-surface-subtle)',
              borderRadius: '999px',
              overflow: 'hidden',
              display: 'flex',
              marginBottom: '16px',
            }}
          >
            <div
              style={{
                width: `${(lowCount / (totalScreened || 1)) * 100}%`,
                backgroundColor: 'var(--primary)',
                transition: 'width 0.5s ease',
              }}
              title={`Low Risk: ${lowCount}`}
            />
            <div
              style={{
                width: `${(modCount / (totalScreened || 1)) * 100}%`,
                backgroundColor: 'var(--risk-mod-border)',
                transition: 'width 0.5s ease',
              }}
              title={`Moderate Risk: ${modCount}`}
            />
            <div
              style={{
                width: `${(highCount / (totalScreened || 1)) * 100}%`,
                backgroundColor: 'var(--risk-high-border)',
                transition: 'width 0.5s ease',
              }}
              title={`High Risk: ${highCount}`}
            />
          </div>

          {/* Breakdown legend */}
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', gap: '12px' }}>
            <div style={{ backgroundColor: 'var(--bg-surface-elevated)', padding: '12px', borderRadius: '10px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '6px', fontSize: '0.75rem', color: 'var(--risk-low-text)', fontWeight: 600 }}>
                <span style={{ width: '8px', height: '8px', borderRadius: '50%', backgroundColor: 'var(--primary)' }} />
                <span>Low Risk</span>
              </div>
              <div style={{ fontSize: '1.4rem', fontWeight: 800, fontFamily: 'var(--font-mono)', marginTop: '4px' }}>
                {lowCount}{' '}
                <span style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>
                  ({Math.round((lowCount / (totalScreened || 1)) * 100)}%)
                </span>
              </div>
            </div>

            <div style={{ backgroundColor: 'var(--bg-surface-elevated)', padding: '12px', borderRadius: '10px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '6px', fontSize: '0.75rem', color: 'var(--risk-mod-text)', fontWeight: 600 }}>
                <span style={{ width: '8px', height: '8px', borderRadius: '50%', backgroundColor: 'var(--risk-mod-border)' }} />
                <span>Moderate</span>
              </div>
              <div style={{ fontSize: '1.4rem', fontWeight: 800, fontFamily: 'var(--font-mono)', marginTop: '4px' }}>
                {modCount}{' '}
                <span style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>
                  ({Math.round((modCount / (totalScreened || 1)) * 100)}%)
                </span>
              </div>
            </div>

            <div style={{ backgroundColor: 'var(--bg-surface-elevated)', padding: '12px', borderRadius: '10px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: '6px', fontSize: '0.75rem', color: 'var(--risk-high-text)', fontWeight: 600 }}>
                <span style={{ width: '8px', height: '8px', borderRadius: '50%', backgroundColor: 'var(--risk-high-border)' }} />
                <span>High Risk</span>
              </div>
              <div style={{ fontSize: '1.4rem', fontWeight: 800, fontFamily: 'var(--font-mono)', marginTop: '4px' }}>
                {highCount}{' '}
                <span style={{ fontSize: '0.75rem', color: 'var(--text-muted)' }}>
                  ({Math.round((highCount / (totalScreened || 1)) * 100)}%)
                </span>
              </div>
            </div>
          </div>
        </div>

        {/* Occupational Exposure Breakdown */}
        <div className="glass-panel" style={{ padding: '24px' }}>
          <h3 style={{ fontSize: '1rem', fontWeight: 700, marginBottom: '16px' }}>
            NER High-Strain Occupational Groups
          </h3>
          <div style={{ display: 'flex', flexDirection: 'column', gap: '10px' }}>
            {Object.entries(analytics.occupational_breakdown).map(([occ, count]) => (
              <div
                key={occ}
                style={{
                  display: 'flex',
                  justifyContent: 'space-between',
                  alignItems: 'center',
                  padding: '10px 14px',
                  backgroundColor: 'var(--bg-surface-elevated)',
                  borderRadius: '8px',
                }}
              >
                <div>
                  <div style={{ fontSize: '0.85rem', fontWeight: 600, color: 'var(--text-main)' }}>{occ}</div>
                  <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>Hilly terrain / repetitive flexion</div>
                </div>
                <div style={{ fontSize: '1rem', fontWeight: 700, fontFamily: 'var(--font-mono)', color: 'var(--accent-cyan)' }}>
                  {count} screened
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>

      {/* Active Camps List */}
      <div className="glass-panel" style={{ padding: '24px' }}>
        <h3 style={{ fontSize: '1rem', fontWeight: 700, marginBottom: '16px', display: 'flex', alignItems: 'center', gap: '8px' }}>
          <MapPin size={18} color="var(--primary)" />
          <span>Active North Eastern Health Camps</span>
        </h3>
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(280px, 1fr))', gap: '16px' }}>
          {camps.map((camp) => (
            <div
              key={camp.id}
              onClick={() => onSelectCamp(camp.id)}
              style={{
                backgroundColor: 'var(--bg-surface-elevated)',
                padding: '16px',
                borderRadius: '12px',
                border: '1px solid var(--border)',
                cursor: 'pointer',
                transition: 'all 0.2s ease',
              }}
            >
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: '8px' }}>
                <span style={{ fontSize: '0.75rem', fontWeight: 700, color: 'var(--accent-cyan)', textTransform: 'uppercase' }}>
                  {camp.state}
                </span>
                <span style={{ fontSize: '0.7rem', color: 'var(--primary)', fontWeight: 600, display: 'flex', alignItems: 'center', gap: '4px' }}>
                  ● Active Camp
                </span>
              </div>
              <h4 style={{ fontSize: '0.95rem', fontWeight: 700, marginBottom: '4px' }}>{camp.camp_name}</h4>
              <p style={{ fontSize: '0.75rem', color: 'var(--text-secondary)', marginBottom: '12px' }}>
                {camp.village_block}, {camp.district}
              </p>
              <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '0.75rem', color: 'var(--text-muted)' }}>
                <span>Lead: {camp.coordinator_name || 'Nodal Officer'}</span>
                <span style={{ fontWeight: 700, color: 'var(--text-main)', fontFamily: 'var(--font-mono)' }}>
                  {camp.total_screened || 7} Patients
                </span>
              </div>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
};
