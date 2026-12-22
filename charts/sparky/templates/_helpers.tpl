{{- define "sparky.labels" -}}
app.kubernetes.io/managed-by: Helm
app.kubernetes.io/part-of: sparky
app.kubernetes.io/instance: {{ .Release.Name }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
{{- end }}

{{- define "sparky.selectorLabels" -}}
app.kubernetes.io/name: sparky
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/* Pod securityContext shared by the dashboard and every CronJob. */}}
{{- define "sparky.podSecurityContext" -}}
runAsNonRoot: true
runAsUser: 1000     # non-root app user in the image
runAsGroup: 1000
fsGroup: 1000
seccompProfile:
  type: RuntimeDefault
{{- end }}

{{- define "sparky.containerSecurityContext" -}}
allowPrivilegeEscalation: false
readOnlyRootFilesystem: true
capabilities:
  drop: [ALL]
{{- end }}

{{/* env list from .Values.env (HOME, DESK_DB_PATH, TZ… — also baked into the image). */}}
{{- define "sparky.env" -}}
{{- range $k, $v := .Values.env }}
- name: {{ $k }}
  value: {{ $v | quote }}
{{- end }}
{{- end }}
