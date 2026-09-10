import React from 'react'
import { Target, Flame, Compass } from 'lucide-react'

// Horizontal bar rows — reads cleanly on a narrow phone screen with no
// rotated labels, whether there are 3 rows (pick-type breakdown) or a
// dozen (one per gameweek by the end of the season).
function BarRows({ data, max, color }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
      {data.map((d, i) => (
        <div key={i}>
          <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: 11, marginBottom: 4, gap: 8 }}>
            <span className="mono" style={{ color: 'var(--muted)', textTransform: 'uppercase', letterSpacing: 0.5 }}>{d.label}</span>
            <span className="mono" style={{ color: 'var(--text)', flexShrink: 0 }}>{d.display}</span>
          </div>
          <div style={{ background: 'var(--bg)', border: '1px solid var(--border)', borderRadius: 3, height: 8, overflow: 'hidden' }}>
            <div style={{
              width: `${max > 0 ? Math.max(0, Math.min(100, (d.value / max) * 100)) : 0}%`,
              height: '100%', background: color, borderRadius: 3,
            }} />
          </div>
        </div>
      ))}
    </div>
  )
}

function ChartCard({ title, children }) {
  return (
    <div style={{ background: 'var(--panel)', border: '1px solid var(--border)', borderRadius: 3, padding: 14, marginBottom: 16 }}>
      <div className="mono" style={{ fontSize: 11, textTransform: 'uppercase', letterSpacing: 1, color: 'var(--muted)', marginBottom: 12 }}>{title}</div>
      {children}
    </div>
  )
}

function StatTile({ icon, label, value }) {
  return (
    <div style={{ background: 'var(--panel)', border: '1px solid var(--border)', borderRadius: 3, padding: '12px 8px', textAlign: 'center' }}>
      <div style={{ display: 'flex', justifyContent: 'center', color: 'var(--gold)', marginBottom: 6 }}>{icon}</div>
      <div style={{ fontWeight: 900, fontSize: 14, lineHeight: 1.25, marginBottom: 2, wordBreak: 'break-word' }}>{value}</div>
      <div className="mono" style={{ fontSize: 9, textTransform: 'uppercase', letterSpacing: 0.5, color: 'var(--muted)' }}>{label}</div>
    </div>
  )
}

// Your form, at a glance and over time — the season-long home for the
// accuracy/streak/profile numbers that used to sit as a banner on the
// picks screen. Built entirely from data the app already has loaded, so
// it costs nothing extra to show.
export default function StatsPanel({ myForm, gwBreakdown, profileBreakdown }) {
  const hasHistory = gwBreakdown.length > 0
  const maxPoints = hasHistory ? Math.max(...gwBreakdown.map(g => g.points), 1) : 1
  const activeTiers = profileBreakdown.filter(t => t.decided > 0)

  return (
    <div>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 8, marginBottom: 20 }}>
        <StatTile icon={<Target size={16} />} label="Accuracy" value={myForm.accuracy !== null ? `${myForm.accuracy}%` : '—'} />
        <StatTile icon={<Flame size={16} />} label="Streak" value={myForm.streak > 0 ? myForm.streak : '—'} />
        <StatTile icon={<Compass size={16} />} label="Style" value={myForm.profile || '—'} />
      </div>

      {!hasHistory ? (
        <div style={{ textAlign: 'center', padding: '60px 0', color: 'var(--muted)', fontSize: 14 }}>
          No results yet — your charts will fill in once gameweeks start finishing.
        </div>
      ) : (
        <>
          <ChartCard title="Accuracy by gameweek">
            <BarRows
              data={gwBreakdown.map(g => ({ label: `GW${g.gwNumber}`, value: g.accuracy, display: `${g.accuracy}% (${g.correct}/${g.decided})` }))}
              max={100}
              color="var(--data)"
            />
          </ChartCard>

          <ChartCard title="Points by gameweek">
            <BarRows
              data={gwBreakdown.map(g => ({ label: `GW${g.gwNumber}`, value: g.points, display: `${g.points} pts` }))}
              max={maxPoints}
              color="var(--gold)"
            />
          </ChartCard>

          {activeTiers.length > 0 && (
            <ChartCard title="Hit rate by pick type">
              <BarRows
                data={activeTiers.map(t => ({ label: t.tier, value: t.accuracy, display: `${t.accuracy}% (${t.correct}/${t.decided})` }))}
                max={100}
                color="var(--data)"
              />
            </ChartCard>
          )}
        </>
      )}
    </div>
  )
}
