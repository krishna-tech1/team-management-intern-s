import { useEffect, useMemo, useState } from "react"
import { Card, CardHeader } from "@/components/ui/Card"
import { Button } from "@/components/ui/Button"
import Spinner from "@/components/ui/Spinner"
import { toast } from "@/components/ui/Toast"
import { employeeService } from "@/services/employeeService"
import { apiClient } from "@/services/apiClient"
import { type Employee } from "@/data/employees"
import { Users, Briefcase, ArrowRight, UserRoundPlus, CheckCircle2, AlertCircle } from "lucide-react"

interface TeamLeadRecord {
  id: number
  teamName?: string | null
  department?: string | null
  user?: {
    email: string
    role: string
    employee?: {
      id: number
      firstName: string
      lastName: string
      department?: string | null
      designation?: string | null
    } | null
  } | null
  teamMembers?: Array<{
    employee: {
      id: number
      firstName: string
      lastName: string
      email: string
      department?: string | null
      designation?: string | null
    }
  }>
}

function getTeamLeadDisplayName(tl: TeamLeadRecord): string {
  const emp = tl.user?.employee
  if (emp) {
    return `${emp.firstName} ${emp.lastName}`.trim()
  }
  return tl.user?.email || tl.teamName || `Team Lead #${tl.id}`
}

export default function AssignTL() {
  const [employees, setEmployees] = useState<Employee[]>([])
  const [teamLeads, setTeamLeads] = useState<TeamLeadRecord[]>([])
  const [selectedEmployee, setSelectedEmployee] = useState("")
  const [selectedTL, setSelectedTL] = useState("")
  const [loading, setLoading] = useState(true)
  const [submitting, setSubmitting] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [lastAssignedMessage, setLastAssignedMessage] = useState<string | null>(null)

  const loadData = async () => {
    setLoading(true)
    setError(null)
    try {
      const [emps, tls] = await Promise.all([
        employeeService.getEmployees(),
        apiClient.get('/admin/teamlead') as Promise<TeamLeadRecord[]>,
      ])
      const assignableEmployees = (emps || []).filter((e) => (e as any).role !== 'TEAM_LEAD')
      const tlList = Array.isArray(tls) ? tls : []
      setEmployees(assignableEmployees)
      setTeamLeads(tlList)
      if (assignableEmployees.length > 0 && !selectedEmployee) {
        setSelectedEmployee(assignableEmployees[0].id)
      }
      if (tlList.length > 0 && !selectedTL) {
        setSelectedTL(String(tlList[0].id))
      }
    } catch (err: any) {
      setError(err.message || 'Failed to load employees and team leads')
    } finally {
      setLoading(false)
    }
  }

  useEffect(() => {
    loadData()
  }, [])

  const selectedEmployeeData = useMemo(
    () => employees.find((employee) => employee.id === selectedEmployee),
    [employees, selectedEmployee],
  )

  const selectedTLData = useMemo(
    () => teamLeads.find((tl) => String(tl.id) === selectedTL),
    [teamLeads, selectedTL],
  )

  const handleAssign = async (event: React.FormEvent) => {
    event.preventDefault()
    if (!selectedEmployee || !selectedTL) {
      toast({ type: 'error', message: 'Please select both an employee and a team lead' })
      return
    }
    setSubmitting(true)
    setLastAssignedMessage(null)
    try {
      await apiClient.post('/admin/teamlead/assign', {
        employeeId: Number(selectedEmployee),
        teamLeadId: Number(selectedTL),
      })
      const msg = `${selectedEmployeeData?.name ?? 'Employee'} assigned to ${selectedTLData ? getTeamLeadDisplayName(selectedTLData) : 'Team Lead'}.`
      setLastAssignedMessage(msg)
      toast({ type: 'success', message: 'Team lead assigned successfully' })
      await loadData()
    } catch (err: any) {
      toast({ type: 'error', message: err.message || 'Failed to assign team lead' })
    } finally {
      setSubmitting(false)
    }
  }

  if (loading) {
    return (
      <div className="flex h-64 items-center justify-center">
        <Spinner size={32} />
      </div>
    )
  }

  return (
    <div className="px-3 md:px-6">
      <div className="mb-6">
        <h1 className="text-3xl font-extrabold tracking-tight text-ink">Assign Team Lead</h1>
        <p className="mt-1 text-sm text-ink-soft">Link employees directly to team leads in the database.</p>
      </div>

      {error && (
        <div className="mb-6 flex items-center justify-between gap-4 rounded-lg border border-red-200 bg-red-50 p-4 text-red-700">
          <div className="flex items-center gap-2">
            <AlertCircle className="h-5 w-5 flex-shrink-0" />
            <span>{error}</span>
          </div>
          <Button variant="outline" size="sm" onClick={loadData}>Retry</Button>
        </div>
      )}

      <div className="grid grid-cols-1 gap-6 xl:grid-cols-[1.15fr_0.85fr]">
        <Card>
          <CardHeader title="Assign Team Lead" />
          <div className="px-6 pb-6">
            <form className="space-y-4" onSubmit={handleAssign}>
              <div>
                <label className="mb-1 block text-xs font-semibold uppercase tracking-wide text-ink-muted">Employee</label>
                <select
                  value={selectedEmployee}
                  onChange={(event) => {
                    setSelectedEmployee(event.target.value)
                    setLastAssignedMessage(null)
                  }}
                  disabled={employees.length === 0 || submitting}
                  className="h-11 w-full rounded-lg border border-line bg-surface px-3 text-sm text-ink"
                >
                  {employees.length === 0 ? (
                    <option value="">No employees available</option>
                  ) : (
                    employees.map((employee) => (
                      <option key={employee.id} value={employee.id}>
                        {employee.name} ({employee.department || employee.team})
                      </option>
                    ))
                  )}
                </select>
              </div>

              <div>
                <label className="mb-1 block text-xs font-semibold uppercase tracking-wide text-ink-muted">Team Lead</label>
                <select
                  value={selectedTL}
                  onChange={(event) => {
                    setSelectedTL(event.target.value)
                    setLastAssignedMessage(null)
                  }}
                  disabled={teamLeads.length === 0 || submitting}
                  className="h-11 w-full rounded-lg border border-line bg-surface px-3 text-sm text-ink"
                >
                  {teamLeads.length === 0 ? (
                    <option value="">No team leads found</option>
                  ) : (
                    teamLeads.map((tl) => (
                      <option key={tl.id} value={String(tl.id)}>
                        {getTeamLeadDisplayName(tl)} ({tl.department || tl.teamName || 'General'})
                      </option>
                    ))
                  )}
                </select>
              </div>

              <div className="rounded-lg border border-line bg-surface-muted p-4">
                <div className="flex items-center gap-2 text-sm font-semibold text-ink">
                  <UserRoundPlus className="h-4 w-4 text-amber-600" />
                  Preview assignment
                </div>
                <div className="mt-3 space-y-2 text-sm text-ink-soft">
                  <div className="flex items-center gap-2 rounded-md bg-white px-3 py-2">
                    <Users className="h-4 w-4" />
                    <span>{selectedEmployeeData?.name ?? "—"}</span>
                  </div>
                  <div className="flex items-center gap-2 rounded-md bg-white px-3 py-2">
                    <Briefcase className="h-4 w-4" />
                    <span>{selectedTLData ? getTeamLeadDisplayName(selectedTLData) : "—"}</span>
                  </div>
                </div>
              </div>

              <div className="flex items-center justify-end gap-2 pt-2">
                <Button
                  variant="primary"
                  type="submit"
                  loading={submitting}
                  disabled={!selectedEmployee || !selectedTL || submitting}
                  icon={<ArrowRight className="h-4 w-4" />}
                >
                  Assign TL
                </Button>
              </div>
            </form>
          </div>
        </Card>

        <Card>
          <CardHeader title="Current Team Lead Roster" />
          <div className="px-6 pb-6 space-y-4">
            {lastAssignedMessage && (
              <div className="flex items-start gap-2 rounded-lg border border-emerald-200 bg-emerald-50 p-4 text-sm font-medium text-emerald-700">
                <CheckCircle2 className="mt-0.5 h-4 w-4 flex-shrink-0" />
                <span>{lastAssignedMessage}</span>
              </div>
            )}

            {teamLeads.length === 0 ? (
              <div className="rounded-lg border border-dashed border-line bg-white p-6 text-center text-sm text-ink-soft">
                No Team Leads found in the database. Create an employee with the Team Lead role first.
              </div>
            ) : (
              teamLeads.map((tl) => {
                const members = tl.teamMembers || []
                return (
                  <div key={tl.id} className="rounded-lg border border-line bg-white p-4 text-sm">
                    <div className="flex items-center justify-between">
                      <div>
                        <p className="font-semibold text-ink">{getTeamLeadDisplayName(tl)}</p>
                        <p className="text-xs text-ink-muted">{tl.department || tl.teamName || 'General'}</p>
                      </div>
                      <span className="rounded-full bg-amber-soft px-2.5 py-1 text-xs font-semibold text-gold-dark">
                        {members.length} {members.length === 1 ? 'Member' : 'Members'}
                      </span>
                    </div>
                    {members.length > 0 ? (
                      <div className="mt-3 flex flex-wrap gap-1.5">
                        {members.map((m) => (
                          <span key={m.employee.id} className="rounded-md bg-surface-muted px-2 py-1 text-xs text-ink">
                            {m.employee.firstName} {m.employee.lastName}
                          </span>
                        ))}
                      </div>
                    ) : (
                      <p className="mt-2 text-xs text-ink-muted">No employees assigned yet.</p>
                    )}
                  </div>
                )
              })
            )}
          </div>
        </Card>
      </div>
    </div>
  )
}
