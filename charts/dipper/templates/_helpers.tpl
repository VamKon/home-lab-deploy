{{- define "dipper.labels" -}}
app.kubernetes.io/managed-by: Helm
app.kubernetes.io/part-of: dipper
app.kubernetes.io/instance: {{ .Release.Name }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
{{- end }}

{{- define "dipper.selectorLabels" -}}
app: dipper
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}
