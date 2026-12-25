import React, { useState, useEffect } from 'react';
import { HealthCamp, PatientScreening, CampAnalytics } from './types';
import { api } from './services/api';
import { Header } from './components/Header';
import { Sidebar, NavTab } from './components/Sidebar';
import { CampOverview } from './pages/CampOverview';
import { PatientRoster } from './pages/PatientRoster';
import { ScreeningDetail } from './pages/ScreeningDetail';
import { EpidemiologyAnalytics } from './pages/EpidemiologyAnalytics';
import { ArUcoCalibrationLab } from './components/ArUcoCalibrationModal';
import { Sparkles, RefreshCw, AlertCircle } from 'lucide-react';

export const App: React.FC = () => {
  const [camps, setCamps] = useState<HealthCamp[]>([]);
  const [selectedCampId, setSelectedCampId] = useState<string>('');
  const [screenings, setScreenings] = useState<PatientScreening[]>([]);
  const [selectedScreening, setSelectedScreening] = useState<PatientScreening | null>(null);
  const [analytics, setAnalytics] = useState<CampAnalytics | null>(null);
  const [activeTab, setActiveTab] = useState<NavTab>('overview');
  const [isDemoMode, setIsDemoMode] = useState<boolean>(false);
  const [isLoading, setIsLoading] = useState<boolean>(true);

  // Load initial data
  const loadData = async () => {
    setIsLoading(true);
    try {
      const [campsData, screeningsData, analyticsData] = await Promise.all([
        api.getCamps(),
        api.getScreenings(selectedCampId || undefined),
        api.getAnalytics(selectedCampId || undefined),
      ]);
      setCamps(campsData);
      setScreenings(screeningsData);
      setAnalytics(analyticsData);
    } catch (err) {
      console.error('Error fetching StrideCare data:', err);
    } finally {
      setIsLoading(false);
    }
  };

  useEffect(() => {
    loadData();
  }, [selectedCampId]);

  // Demo Mode toggle
  const toggleDemoMode = () => {
    setIsDemoMode((prev) => !prev);
  };

  const handleSelectScreening = (screening: PatientScreening) => {
    setSelectedScreening(screening);
  };

  const handleBackToRoster = () => {
    setSelectedScreening(null);
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', minHeight: '100vh', backgroundColor: 'var(--bg-primary)' }}>
      {/* Header */}
      <Header
        camps={camps}
        selectedCampId={selectedCampId}
        onSelectCamp={(id) => {
          setSelectedCampId(id);
          setSelectedScreening(null);
        }}
        isDemoMode={isDemoMode}
        onToggleDemoMode={toggleDemoMode}
      />

      {/* Demo Mode Banner when active */}
      {isDemoMode && (
        <div
          style={{
            backgroundColor: 'rgba(245, 158, 11, 0.15)',
            borderBottom: '1px solid var(--risk-mod-border)',
            padding: '8px 24px',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            fontSize: '0.8rem',
            color: 'var(--risk-mod-text)',
            fontWeight: 600,
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <Sparkles size={16} />
            <span>
              HACKATHON DEMO MODE ACTIVE · Pre-calibrated ArUco kinematic gait sessions and tea plucker / hill farmer profiles loaded.
            </span>
          </div>
          <button
            onClick={() => setIsDemoMode(false)}
            style={{
              background: 'transparent',
              border: 'none',
              color: 'var(--risk-mod-text)',
              fontSize: '0.75rem',
              textDecoration: 'underline',
              cursor: 'pointer',
            }}
          >
            Dismiss
          </button>
        </div>
      )}

      {/* Main Content Layout */}
      <div style={{ display: 'flex', flex: 1, overflow: 'hidden' }}>
        {/* Sidebar */}
        <Sidebar
          activeTab={activeTab}
          onSelectTab={(tab) => {
            setActiveTab(tab);
            setSelectedScreening(null);
          }}
          screeningsCount={screenings.length}
        />

        {/* Viewport */}
        <main
          style={{
            flex: 1,
            padding: '28px',
            overflowY: 'auto',
            maxHeight: 'calc(100vh - 73px)',
          }}
        >
          {selectedScreening ? (
            <ScreeningDetail
              screening={selectedScreening}
              onBack={handleBackToRoster}
            />
          ) : activeTab === 'overview' && analytics ? (
            <CampOverview
              analytics={analytics}
              camps={camps}
              onSelectCamp={(id) => {
                setSelectedCampId(id);
                setActiveTab('roster');
              }}
              onNavigateRoster={() => setActiveTab('roster')}
            />
          ) : activeTab === 'roster' ? (
            <PatientRoster
              screenings={screenings}
              onSelectScreening={handleSelectScreening}
            />
          ) : activeTab === 'epidemiology' && analytics ? (
            <EpidemiologyAnalytics analytics={analytics} />
          ) : activeTab === 'aruco' ? (
            <ArUcoCalibrationLab />
          ) : (
            <div style={{ textAlign: 'center', padding: '60px', color: 'var(--text-muted)' }}>
              Loading StrideCare Tele-Triage telemetry...
            </div>
          )}
        </main>
      </div>
    </div>
  );
};
