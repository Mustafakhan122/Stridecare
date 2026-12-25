import React from 'react';
import { Activity, Wifi, ShieldAlert, Sparkles, MapPin } from 'lucide-react';
import { HealthCamp } from '../types';

interface Props {
  camps: HealthCamp[];
  selectedCampId: string;
  onSelectCamp: (id: string) => void;
  isDemoMode: boolean;
  onToggleDemoMode: () => void;
}

export const Header: React.FC<Props> = ({
  camps,
  selectedCampId,
  onSelectCamp,
  isDemoMode,
  onToggleDemoMode,
}) => {
  return (
    <header
      style={{
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between',
        padding: '16px 28px',
        backgroundColor: 'var(--bg-surface)',
        borderBottom: '1px solid var(--border)',
        position: 'sticky',
        top: 0,
        zIndex: 50,
      }}
    >
      <div style={{ display: 'flex', alignItems: 'center', gap: '14px' }}>
        <div
          style={{
            width: '40px',
            height: '40px',
            borderRadius: '10px',
            backgroundColor: 'var(--primary)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            boxShadow: '0 0 16px var(--primary-glow)',
          }}
        >
          <Activity size={24} color="#ffffff" />
        </div>
        <div>
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <h1 style={{ fontSize: '1.25rem', fontWeight: 800, letterSpacing: '-0.02em' }}>
              StrideCare
            </h1>
            <span
              style={{
                fontSize: '0.65rem',
                backgroundColor: 'rgba(6, 182, 212, 0.2)',
                color: 'var(--accent-cyan)',
                border: '1px solid rgba(6, 182, 212, 0.4)',
                padding: '2px 6px',
                borderRadius: '4px',
                fontWeight: 700,
                textTransform: 'uppercase',
              }}
            >
              NER Tele-Triage
            </span>
          </div>
          <p style={{ fontSize: '0.75rem', color: 'var(--text-secondary)' }}>
            Edge-AI Knee Osteoarthritis & Gait Kinematics Tele-Platform
          </p>
        </div>
      </div>

      <div style={{ display: 'flex', alignItems: 'center', gap: '16px' }}>
        {/* Camp Filter Dropdown */}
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
          <MapPin size={16} color="var(--accent-cyan)" />
          <select
            value={selectedCampId}
            onChange={(e) => onSelectCamp(e.target.value)}
            style={{
              backgroundColor: 'transparent',
              color: 'var(--text-main)',
              border: 'none',
              fontSize: '0.85rem',
              fontWeight: 500,
              cursor: 'pointer',
            }}
          >
            <option value="" style={{ background: '#111c34' }}>All NER Camps</option>
            {camps.map((camp) => (
              <option key={camp.id} value={camp.id} style={{ background: '#111c34' }}>
                {camp.camp_name} ({camp.district}, {camp.state})
              </option>
            ))}
          </select>
        </div>

        {/* Demo Mode Toggle Button */}
        <button
          onClick={onToggleDemoMode}
          style={{
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            padding: '7px 14px',
            borderRadius: '8px',
            backgroundColor: isDemoMode ? 'rgba(245, 158, 11, 0.2)' : 'var(--bg-surface-elevated)',
            border: `1px solid ${isDemoMode ? 'var(--risk-mod-border)' : 'var(--border)'}`,
            color: isDemoMode ? 'var(--risk-mod-text)' : 'var(--text-secondary)',
            fontWeight: 600,
            fontSize: '0.8rem',
            transition: 'all 0.2s ease',
          }}
        >
          <Sparkles size={15} color={isDemoMode ? '#fbbf24' : '#94a3b8'} />
          <span>{isDemoMode ? 'Demo Mode Active' : 'Enable Demo Mode'}</span>
        </button>

        {/* Online / Edge Sync Status Indicator */}
        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            gap: '6px',
            fontSize: '0.8rem',
            color: 'var(--text-secondary)',
            backgroundColor: 'rgba(16, 185, 129, 0.1)',
            padding: '6px 12px',
            borderRadius: '8px',
            border: '1px solid rgba(16, 185, 129, 0.3)',
          }}
        >
          <Wifi size={15} color="var(--primary)" />
          <span style={{ color: 'var(--primary)', fontWeight: 600 }}>Sync Live</span>
        </div>
      </div>
    </header>
  );
};
