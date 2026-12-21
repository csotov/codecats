import React from 'react';
import {spring} from 'remotion';
import {fps, MONO} from './scene';

export const panelIn = (f, start, dur = 14) =>
  spring({frame: f - start, fps, config: {damping: 16, stiffness: 180}, durationInFrames: dur});

export function Chip({children, color = '#ffd86b', size = 30, mono = false, extra}) {
  return <div style={{
    display: 'inline-block', padding: '10px 22px', borderRadius: 18,
    background: 'rgba(11,16,38,.86)', border: `3px solid ${color}`,
    color, fontSize: size, fontWeight: 800,
    fontFamily: mono ? MONO : 'system-ui, sans-serif',
    boxShadow: '0 6px 24px rgba(0,0,0,.35)', maxWidth: 640,
    lineHeight: 1.25, ...extra,
  }}>{children}</div>;
}

export function Dim() {
  return <div style={{position: 'absolute', inset: 0, background: 'rgba(11,16,38,.88)'}}/>;
}

export function TopChip({children, color, mono}) {
  return <div style={{position: 'absolute', top: 70, left: 0, right: 0, textAlign: 'center'}}>
    <Chip color={color} size={30} mono={mono}>{children}</Chip>
  </div>;
}
