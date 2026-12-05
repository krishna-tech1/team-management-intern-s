import { useEffect, useState } from 'react'
import { useAuth } from '@/context/AuthContext'
import { Card, CardHeader } from '@/components/ui/Card'
import { PageHeader } from '@/components/ui/PageHeader'
import { Avatar } from '@/components/ui/Avatar'
import { employeeService } from '@/services/employeeService'
import { taskService } from '@/services/taskService'
import { clientService } from '@/services/clientService'

export default function Settings() {
  const { user } = useAuth()
  const [teamCount, setTeamCount] = useState(0)
  const [clientCount, setClientCount] = useState(0)
  const [completionRate, setCompletionRate] = useState(0)

  useEffect(() => {
    Promise.all([
      employeeService.getEmployees().catch(() => []),
      clientService.getClients().catch(() => []),
      taskService.getTasks().catch(() => []),
    ]).then(([emps, clis, tasks]) => {
      setTeamCount(emps.length)
      setClientCount(clis.length)
      const completed = tasks.filter((t) => t.status === 'Completed').length
      setCompletionRate(tasks.length > 0 ? Math.round((completed / tasks.length) * 100) : 0)
    })
  }, [])

  const displayName = user?.name || 'Team Lead'
  const displayEmail = user?.email || ''
  const displayRole = user?.role || 'Team Lead'

  return (
    <div style={{ padding: '24px' }}>
      <PageHeader
        title="Profile & Role Overview"
        subtitle="Account details and live team metrics from the database."
      />

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-3 mt-6">
        <div className="lg:col-span-2 space-y-6">
          <Card>
            <CardHeader title="Account Information" />
            <div style={{ padding: '0 24px 24px 24px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 20, marginBottom: 24 }}>
                <Avatar name={displayName} size={72} />
                <div>
                  <h3 style={{ fontSize: 18, fontWeight: 700, margin: 0, color: 'var(--color-ink)' }}>{displayName}</h3>
                  <p style={{ fontSize: 13, color: 'var(--color-ink-soft)', margin: '4px 0 0 0' }}>{displayRole}</p>
                </div>
              </div>

              <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
                <div>
                  <label style={{ fontSize: 12, fontWeight: 600, color: 'var(--color-ink-soft)' }}>Full Name</label>
                  <input
                    type="text"
                    value={displayName}
                    disabled
                    style={{ width: '100%', padding: '10px 14px', border: '1px solid var(--color-line)', borderRadius: 8, fontSize: 14, background: 'var(--color-line-soft)', color: 'var(--color-ink-muted)', cursor: 'not-allowed', outline: 'none', marginTop: 4 }}
                  />
                </div>
                <div>
                  <label style={{ fontSize: 12, fontWeight: 600, color: 'var(--color-ink-soft)' }}>Official Email</label>
                  <input
                    type="email"
                    value={displayEmail}
                    disabled
                    style={{ width: '100%', padding: '10px 14px', border: '1px solid var(--color-line)', borderRadius: 8, fontSize: 14, background: 'var(--color-line-soft)', color: 'var(--color-ink-muted)', cursor: 'not-allowed', outline: 'none', marginTop: 4 }}
                  />
                </div>
              </div>
            </div>
          </Card>
        </div>

        <div className="space-y-6">
          <Card>
            <CardHeader title="Role & Performance" />
            <div style={{ padding: '0 24px 24px 24px', display: 'flex', flexDirection: 'column', gap: 16 }}>
              <div style={{ borderBottom: '1px solid var(--color-line)', paddingBottom: 12 }}>
                <div style={{ fontSize: 11, fontWeight: 700, color: 'var(--color-ink-soft)', textTransform: 'uppercase', letterSpacing: '0.5px' }}>Assigned Role</div>
                <div style={{ fontSize: 16, fontWeight: 700, color: 'var(--color-ink)', marginTop: 4 }}>{displayRole}</div>
              </div>

              <div style={{ borderBottom: '1px solid var(--color-line)', paddingBottom: 12 }}>
                <div style={{ fontSize: 11, fontWeight: 700, color: 'var(--color-ink-soft)', textTransform: 'uppercase', letterSpacing: '0.5px' }}>Team Members</div>
                <div style={{ fontSize: 16, fontWeight: 700, color: 'var(--color-ink)', marginTop: 4 }}>{teamCount} Active Members</div>
              </div>

              <div style={{ borderBottom: '1px solid var(--color-line)', paddingBottom: 12 }}>
                <div style={{ fontSize: 11, fontWeight: 700, color: 'var(--color-ink-soft)', textTransform: 'uppercase', letterSpacing: '0.5px' }}>Managed Clients</div>
                <div style={{ fontSize: 16, fontWeight: 700, color: 'var(--color-ink)', marginTop: 4 }}>{clientCount} Accounts</div>
              </div>

              <div>
                <div style={{ fontSize: 11, fontWeight: 700, color: 'var(--color-ink-soft)', textTransform: 'uppercase', letterSpacing: '0.5px' }}>Task Completion Rate</div>
                <div style={{ fontSize: 24, fontWeight: 800, color: 'var(--color-success)', marginTop: 4 }}>{completionRate}%</div>
                <div className="h-2 w-full bg-neutral-100 rounded-full overflow-hidden mt-2">
                  <div className="h-full bg-success rounded-full" style={{ width: `${completionRate}%` }} />
                </div>
              </div>
            </div>
          </Card>
        </div>
      </div>
    </div>
  )
}
