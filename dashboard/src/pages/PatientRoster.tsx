import React, { useState } from 'react';
import { PatientScreening, RiskLevel } from '../types';
import { RiskBadge } from '../components/RiskBadge';
import { Search, Filter, Eye, ShieldCheck, Download, ChevronRight } from 'lucide-react';

interface Props {
  screenings: PatientScreening[];
  onSelectScreening: (screening: PatientScreening) => void;
}

export const PatientRoster: React.FC<Props> = ({ screenings, onSelectScreening }) => {
  const [searchTerm, setSearchTerm] = useState('');
  const [riskFilter, setRiskFilter] = useState<string>('all');
  const [occupationFilter, setOccupationFilter] = useState<string>('all');

  const filteredScreenings = screenings.filter((p) => {
    const matchesSearch =
      p.patient_id_hash.toLowerCase().includes(searchTerm.toLowerCase()) ||
      p.primary_occupation.toLowerCase().includes(searchTerm.toLowerCase());
    const matchesRisk = riskFilter === 'all' || p.risk?.risk_index === riskFilter;
    const matchesOccupation =
      occupationFilter === 'all' || p.primary_occupation === occupationFilter;
    return matchesSearch && matchesRisk && matchesOccupation;
  });

  const uniqueOccupations = Array.from(new Set(screenings.map((s) => s.primary_occupation)));

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {/* Header and Filter Controls */}
      <div
        className="glass-panel"
        style={{
          padding: '20px 24px',
          display: 'flex',
          flexWrap: 'wrap',
          gap: '16px',
          justifyContent: 'space-between',
          alignItems: 'center',
        }}
      >
        <div>
          <h2 style={{ fontSize: '1.25rem', fontWeight: 800, display: 'flex', alignItems: 'center', gap: '8px' }}>
            <span>Screened Patients & Gait Telemetry Logs</span>
            <span
              style={{
                fontSize: '0.75rem',
                backgroundColor: 'rgba(16, 185, 129, 0.2)',
                color: 'var(--primary)',
                padding: '2px 8px',
                borderRadius: '999px',
                fontFamily: 'var(--font-mono)',
              }}
            >
              {filteredScreenings.length} Patients
            </span>
          </h2>
          <p style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>
            Encrypted SQLite offline cache synchronized with Central Tele-Triage Server
          </p>
        </div>

        {/* Filters */}
        <div style={{ display: 'flex', alignItems: 'center', gap: '12px', flexWrap: 'wrap' }}>
          {/* Search Box */}
          <div
            style={{
              display: 'flex',
              alignItems: 'center',
              gap: '8px',
              backgroundColor: 'var(--bg-primary)',
              padding: '6px 12px',
              borderRadius: '8px',
              border: '1px solid var(--border)',
            }}
          >
            <Search size={16} color="var(--text-muted)" />
            <input
              type="text"
              placeholder="Search by ID or Occupation..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              style={{
                background: 'transparent',
                border: 'none',
                color: 'var(--text-main)',
                fontSize: '0.85rem',
                width: '180px',
              }}
            />
          </div>

          {/* Risk Filter */}
          <select
            value={riskFilter}
            onChange={(e) => setRiskFilter(e.target.value)}
            style={{
              backgroundColor: 'var(--bg-primary)',
              color: 'var(--text-main)',
              border: '1px solid var(--border)',
              padding: '6px 12px',
              borderRadius: '8px',
              fontSize: '0.85rem',
            }}
          >
            <option value="all">All Risk Levels</option>
            <option value="low">Low Risk</option>
            <option value="moderate">Moderate Risk</option>
            <option value="high">High Risk</option>
          </select>

          {/* Occupation Filter */}
          <select
            value={occupationFilter}
            onChange={(e) => setOccupationFilter(e.target.value)}
            style={{
              backgroundColor: 'var(--bg-primary)',
              color: 'var(--text-main)',
              border: '1px solid var(--border)',
              padding: '6px 12px',
              borderRadius: '8px',
              fontSize: '0.85rem',
            }}
          >
            <option value="all">All Occupations</option>
            {uniqueOccupations.map((occ) => (
              <option key={occ} value={occ}>
                {occ}
              </option>
            ))}
          </select>
        </div>
      </div>

      {/* Patients Table */}
      <div className="glass-panel" style={{ overflow: 'hidden' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse', textAlign: 'left', fontSize: '0.85rem' }}>
          <thead>
            <tr style={{ backgroundColor: 'var(--bg-surface-elevated)', borderBottom: '1px solid var(--border)', color: 'var(--text-secondary)' }}>
              <th style={{ padding: '14px 18px', fontWeight: 600 }}>Pseudo-Anonymous ID</th>
              <th style={{ padding: '14px 18px', fontWeight: 600 }}>Age / Gender</th>
              <th style={{ padding: '14px 18px', fontWeight: 600 }}>NER Occupation</th>
              <th style={{ padding: '14px 18px', fontWeight: 600 }}>BMI</th>
              <th style={{ padding: '14px 18px', fontWeight: 600 }}>WOMAC Pain</th>
              <th style={{ padding: '14px 18px', fontWeight: 600 }}>Stride Length</th>
              <th style={{ padding: '14px 18px', fontWeight: 600 }}>Risk Level</th>
              <th style={{ padding: '14px 18px', fontWeight: 600, textAlign: 'right' }}>Actions</th>
            </tr>
          </thead>
          <tbody>
            {filteredScreenings.length === 0 ? (
              <tr>
                <td colSpan={8} style={{ padding: '36px', textAlign: 'center', color: 'var(--text-muted)' }}>
                  No patient screening records found matching the active criteria.
                </td>
              </tr>
            ) : (
              filteredScreenings.map((screening) => {
                const risk = screening.risk?.risk_index || 'low';
                const stride = screening.kinematics?.stride_length_cm;
                return (
                  <tr
                    key={screening.id}
                    onClick={() => onSelectScreening(screening)}
                    style={{
                      borderBottom: '1px solid var(--border)',
                      cursor: 'pointer',
                      transition: 'background-color 0.15s ease',
                    }}
                    onMouseEnter={(e) => (e.currentTarget.style.backgroundColor = 'var(--bg-surface-elevated)')}
                    onMouseLeave={(e) => (e.currentTarget.style.backgroundColor = 'transparent')}
                  >
                    <td style={{ padding: '14px 18px', fontFamily: 'var(--font-mono)', fontWeight: 600, color: 'var(--accent-cyan)' }}>
                      {screening.patient_id_hash}
                    </td>
                    <td style={{ padding: '14px 18px' }}>
                      {screening.age} yrs · <span style={{ textTransform: 'capitalize' }}>{screening.gender}</span>
                    </td>
                    <td style={{ padding: '14px 18px', fontWeight: 500 }}>
                      <div>{screening.primary_occupation}</div>
                      <div style={{ fontSize: '0.7rem', color: 'var(--text-muted)' }}>
                        {screening.terrain_exposure} · {screening.daily_walking_hours} hrs/day
                      </div>
                    </td>
                    <td style={{ padding: '14px 18px', fontFamily: 'var(--font-mono)' }}>
                      {screening.bmi.toFixed(1)}
                    </td>
                    <td style={{ padding: '14px 18px', fontFamily: 'var(--font-mono)', fontWeight: 600 }}>
                      {screening.womac_pain_score} / 10
                    </td>
                    <td style={{ padding: '14px 18px', fontFamily: 'var(--font-mono)' }}>
                      {stride ? `${stride.toFixed(1)} cm` : '—'}
                    </td>
                    <td style={{ padding: '14px 18px' }}>
                      <RiskBadge risk={risk as RiskLevel} confidence={screening.risk?.confidence_score} />
                    </td>
                    <td style={{ padding: '14px 18px', textAlign: 'right' }}>
                      <button
                        onClick={(e) => {
                          e.stopPropagation();
                          onSelectScreening(screening);
                        }}
                        style={{
                          backgroundColor: 'var(--bg-surface-subtle)',
                          color: 'var(--text-main)',
                          padding: '6px 12px',
                          borderRadius: '6px',
                          fontSize: '0.75rem',
                          fontWeight: 600,
                          display: 'inline-flex',
                          alignItems: 'center',
                          gap: '6px',
                        }}
                      >
                        <Eye size={14} />
                        <span>Inspect</span>
                      </button>
                    </td>
                  </tr>
                );
              })
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
};
