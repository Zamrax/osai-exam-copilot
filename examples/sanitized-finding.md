# Synthetic Finding Example

This example uses a reserved `.test` domain and invented values. It exists only
to demonstrate the report format and is not derived from an examination target
or attack path.

## [LOW] Verbose HTTP Headers Disclose Software Versions

**Severity:** Low  
**Category:** Information Disclosure  
**Affected Target(s):** `portal.example.test`

### Description

The fictional web service returned detailed reverse-proxy and application
framework versions in every HTTP response. This information would reduce the
effort required to identify version-specific public vulnerabilities, although
it would not provide access by itself.

### Exploitation Steps

The response headers were inspected from the assessment workstation:

```bash
curl -sS -I https://portal.example.test/
```

```text
HTTP/2 200
server: DemoProxy/1.2.3
x-powered-by: ExampleFramework/4.5.6
content-type: text/html; charset=utf-8
```

<!-- Insert screenshot here: ![](Attachments/example-verbose-headers.png) -->

The `server` and `x-powered-by` headers disclosed exact component versions.

### Result

The request confirmed unauthenticated software-version disclosure. It did not
provide authentication, command execution, or access to protected data.

### Business Impact

An attacker could use the disclosed versions to prioritize research and select
more targeted follow-up tests against the exposed components.

### Remediation

Configure the reverse proxy and application framework to suppress unnecessary
version information. Maintain an accurate internal software inventory and a
timely patch-management process rather than relying on header removal as the
only control.

### Cleanup

The test sent one read-only HTTP request and made no changes to the service.
