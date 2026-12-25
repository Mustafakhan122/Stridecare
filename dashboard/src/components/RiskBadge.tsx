import React from 'react';
import { RiskLevel } from '../types';
import { AlertCircle, AlertTriangle, CheckCircle2 } from 'lucide-react';

interface Props {
  risk: RiskLevel;
  confidence?: number;
  showIcon?: boolean;
}

export const RiskBadge: React.FC<Props> = ({ risk, confidence, showIcon = true }) => {
  const getBadgeClass = () => {
    switch (risk.toLowerCase()) {
      case 'low':
        return 'badge-low';
      case 'moderate':
        return 'badge-moderate';
      case 'high':
        return 'badge-high';
      default:
        return 'badge-low';
    }
  };

  const getIcon = () => {
    switch (risk.toLowerCase()) {
      case 'low':
        return <CheckCircle2 size={13} />;
      case 'moderate':
        return <AlertTriangle size={13} />;
      case 'high':
        return <AlertCircle size={13} />;
      default:
        return null;
    }
  };

  return (
    <span className={`badge ${getBadgeClass()}`}>
      {showIcon && getIcon()}
      <span>{risk.toUpperCase()} RISK</span>
      {confidence !== undefined && (
        <span style={{ opacity: 0.8, fontSize: '0.65rem' }}>
          ({Math.round(confidence * 100)}%)
        </span>
      )}
    </span>
  );
};
