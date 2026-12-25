import React from 'react';
import {
  LayoutDashboard,
  Users,
  Compass,
  BarChart3,
  QrCode,
  HeartHandshake,
  Database,
} from 'lucide-react';

export type NavTab = 'overview' | 'roster' | 'epidemiology' | 'aruco';

interface Props {
  activeTab: NavTab;
  onSelectTab: (tab: NavTab) => void;
  screeningsCount: number;
}

export const Sidebar: React.FC<Props> = ({ activeTab, onSelectTab, screeningsCount }) => {
  const navItems = [
    { id: 'overview', label: 'Camp Overview', icon: LayoutDashboard },
    {
      id: 'roster',
      label: 'Patient Screenings',
      icon: Users,
      badge: screeningsCount > 0 ? screeningsCount : undefined,
    },
    { id: 'epidemiology', label: 'NER Epidemiology', icon: BarChart3 },
    { id: 'aruco', label: 'ArUco Calibration Lab', icon: QrCode },
  ];

  return (
    <aside
      style={{
        width: '260px',
        backgroundColor: 'var(--bg-surface)',
        borderRight: '1px solid var(--border)',
        padding: '24px 16px',
        display: 'flex',
        flexDirection: 'column',
        justifyContent: 'space-between',
        flexShrink: 0,
      }}
    >
      <div>
        <div style={{ padding: '0 12px 16px', color: 'var(--text-muted)', fontSize: '0.7rem', fontWeight: 700, letterSpacing: '0.08em', textTransform: 'uppercase' }}>
          Clinical Navigation
        </div>
        <nav style={{ display: 'flex', flexDirection: 'column', gap: '6px' }}>
          {navItems.map((item) => {
            const Icon = item.icon;
            const isActive = activeTab === item.id;
            return (
              <button
                key={item.id}
                onClick={() => onSelectTab(item.id as NavTab)}
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'space-between',
                  width: '100%',
                  padding: '10px 14px',
                  borderRadius: 'var(--radius-md)',
                  backgroundColor: isActive ? 'var(--primary-glow)' : 'transparent',
                  color: isActive ? 'var(--primary)' : 'var(--text-secondary)',
                  border: isActive ? '1px solid rgba(16, 185, 129, 0.4)' : '1px solid transparent',
                  fontWeight: isActive ? 600 : 500,
                  fontSize: '0.85rem',
                  textAlign: 'left',
                  transition: 'all 0.15s ease',
                }}
              >
                <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                  <Icon size={18} color={isActive ? 'var(--primary)' : 'var(--text-muted)'} />
                  <span>{item.label}</span>
                </div>
                {item.badge !== undefined && (
                  <span
                    style={{
                      fontSize: '0.7rem',
                      fontWeight: 700,
                      backgroundColor: 'var(--bg-surface-subtle)',
                      color: 'var(--accent-cyan)',
                      padding: '2px 8px',
                      borderRadius: '999px',
                    }}
                  >
                    {item.badge}
                  </span>
                )}
              </button>
            );
          })}
        </nav>
      </div>

      {/* Occupational Multiplier & Safety Info Footer */}
      <div
        className="glass-panel"
        style={{
          padding: '14px',
          borderRadius: '12px',
          border: '1px solid rgba(255, 255, 255, 0.05)',
        }}
      >
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px', marginBottom: '8px' }}>
          <HeartHandshake size={16} color="var(--accent-cyan)" />
          <span style={{ fontSize: '0.75rem', fontWeight: 700, color: 'var(--text-main)' }}>
            NER Calibration Active
          </span>
        </div>
        <p style={{ fontSize: '0.7rem', color: 'var(--text-secondary)', lineHeight: 1.4 }}>
          Jhum Cultivator: 1.45×<br />
          Tea Plucker: 1.40×<br />
          Hill Terrain Porter: 1.30×
        </p>
        <div
          style={{
            marginTop: '10px',
            paddingTop: '8px',
            borderTop: '1px solid rgba(255, 255, 255, 0.08)',
            fontSize: '0.65rem',
            color: 'var(--text-muted)',
          }}
        >
          ICMR Non-Invasive Triage Protocol v2.4
        </div>
      </div>
    </aside>
  );
};
