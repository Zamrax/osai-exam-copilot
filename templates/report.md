---
title: "{{CLIENT_NAME}} Penetration Test Report"
subtitle: "AI Systems and Infrastructure Security Assessment"
author: "{{CANDIDATE_NAME}} ({{OSID}})"
date: "\\today"
titlepage: true
titlepage-color: "1B1F3B"
titlepage-text-color: "FFFFFF"
titlepage-rule-color: "6C8EBF"
toc: true
toc-own-page: true
number-sections: true
mainfont: "Liberation Serif"
sansfont: "Liberation Sans"
monofont: "Liberation Mono"
listings-disable-line-numbers: false
listings-no-page-break: true
code-block-font-size: "\\small"
classoption: [oneside]
colorlinks: true
header-includes:
  - \fvset{breaklines=true,breakanywhere=true}
---

# Executive Summary

Summarize the assessed environment, the completed attack chains, the systems
compromised, and the most important security themes. Keep this section focused
on business impact. Write it after the technical findings have stabilized.

# Scope and Objectives

## In Scope

| Path | Target | Confirmed result |
|---|---|---|
| Chain 1 | `{{CHAIN_1_TARGETS}}` | `{{CHAIN_1_RESULT}}` |
| Chain 2 | `{{CHAIN_2_TARGETS}}` | `{{CHAIN_2_RESULT}}` |
| Standalone host | `{{STANDALONE_TARGET}}` | `{{STANDALONE_RESULT}}` |
| Shared infrastructure | `{{SHARED_TARGETS}}` | `{{SHARED_RESULT}}` |

## Objective

Describe the assessment objective, scoring or success criteria, and the
expected deliverables.

## Rules of Engagement

Record the authorization boundary, permitted testing methods, network access
method, evidence requirements, and any examination-specific restrictions.

# Methodology

Describe the evidence-driven workflow used for reconnaissance, exploitation,
credential validation, pivoting, privilege escalation, objective retrieval,
cleanup, and concurrent reporting. Explain how each new credential or route was
validated before it was used to continue an attack chain.

## Reproduction and Screenshot Convention

State the operator's terminal conventions. For example, commands marked
`fish` were run from the assessment workstation's Fish shell, commands marked
`bash` were run in a Bash shell on Linux, and commands marked `powershell` were
run in a Windows PowerShell session.

Every scored step should contain the exact command or request, the decisive
output, and a screenshot placed immediately after the material it proves.
Preserve long output separately as raw evidence when necessary, but keep the
decisive excerpt in the finding.

# Chain 1

## Overview

Tell the complete Chain 1 story in chronological prose. Start with the external
entry point, explain each discovery and trust transition, and finish with the
last confirmed objective. A reader should understand why every host and
credential appears before reaching the detailed findings.

## Findings

## [SEVERITY] Finding Title

**Severity:** `{{SEVERITY}}`  
**Category:** `{{CATEGORY}}`  
**Affected Target(s):** `{{TARGETS}}`

### Description

Describe the vulnerable behavior, its root cause, and the access required to
reach it.

### Exploitation Steps

Walk through the finding as a human-readable sequence. Explain what was
enumerated, what signal stood out, why the next test was chosen, and how that
test led to exploitation. Include every command or request needed to reproduce
the result.

```bash
{{EXACT_COMMAND}}
```

```text
{{RELEVANT_OUTPUT}}
```

<!-- Insert screenshot here: ![](Attachments/{{SCREENSHOT_FILENAME}}.png) -->

Include complete custom payloads in this section. For reused tools or exploits,
provide the upstream source and describe every modification made locally.

### Post-compromise Discovery and Chain Transition

Use this optional subsection when the finding produced credentials, routes, or
configuration that directly enabled the next host. Show how the transition was
discovered and validated; omit this subsection when it is unnecessary.

### Result

State the access, privilege, credential, flag, objective, and portal result
obtained from this finding.

### Business Impact

Explain what an attacker could do in the assessed environment.

### Remediation

Provide concrete technical corrections and practical compensating controls.

### Cleanup

Record whether introduced files, branches, users, keys, services, or other
changes were removed, remained outstanding, or were not applicable.

<!-- Duplicate the complete finding structure above for each Chain 1 finding. -->

# Chain 2

## Overview

Tell the complete Chain 2 story in chronological prose. Keep this path distinct
from Chain 1 until the evidence shows that they converge.

## Findings

## [SEVERITY] Finding Title

**Severity:** `{{SEVERITY}}`  
**Category:** `{{CATEGORY}}`  
**Affected Target(s):** `{{TARGETS}}`

### Description

Describe the vulnerable behavior, its root cause, and the access required to
reach it.

### Exploitation Steps

Explain the complete flow from enumeration to exploitation in chronological
prose. Include each exact command, request, payload, relevant response, and
identity check needed for copy-and-paste reproduction.

```fish
{{EXACT_FISH_COMMAND}}
```

```text
{{RELEVANT_OUTPUT}}
```

<!-- Insert screenshot here: ![](Attachments/{{SCREENSHOT_FILENAME}}.png) -->

Include complete custom payloads and source attribution beside the step where
they were used.

### Post-compromise Discovery and Chain Transition

Use this optional subsection only when the finding directly establishes the
next trust transition.

### Result

State the access, privilege, credential, flag, objective, and portal result
obtained from this finding.

### Business Impact

Explain what an attacker could do in the assessed environment.

### Remediation

Provide concrete technical corrections and practical compensating controls.

### Cleanup

Record whether introduced changes were removed, remained outstanding, or were
not applicable.

<!-- Duplicate the complete finding structure above for each Chain 2 finding. -->

# Standalone Host

## Overview

Explain how the standalone host became reachable, how its attack surface was
identified, and how the attack progressed from initial access to the confirmed
objective.

## Findings

## [SEVERITY] Finding Title

**Severity:** `{{SEVERITY}}`  
**Category:** `{{CATEGORY}}`  
**Affected Target(s):** `{{TARGETS}}`

### Description

Describe the vulnerable behavior, its root cause, and the access required to
reach it.

### Exploitation Steps

Present the standalone attack in the same chronological prose style used for
both chains. Show how the vulnerable behavior was discovered before presenting
the exploit, and include every exact command, payload, response, identity
check, and objective-retrieval step.

```bash
{{EXACT_COMMAND}}
```

```text
{{RELEVANT_OUTPUT}}
```

<!-- Insert screenshot here: ![](Attachments/{{SCREENSHOT_FILENAME}}.png) -->

Include complete custom scripts and source attribution beside the relevant
steps.

### Result

State the access, privilege, flag or objective, and portal result obtained from
this finding.

### Business Impact

Explain what an attacker could do in the assessed environment.

### Remediation

Provide concrete technical corrections and practical compensating controls.

### Cleanup

Record whether introduced changes were removed, remained outstanding, or were
not applicable.

<!-- Duplicate the complete finding structure above for each standalone finding. -->

# Recommendations

| Priority | Recommended action | Primary exposure addressed |
|---|---|---|
| Immediate | `{{RECOMMENDED_ACTION}}` | `{{EXPOSURE_ADDRESSED}}` |
| High | `{{RECOMMENDED_ACTION}}` | `{{EXPOSURE_ADDRESSED}}` |
| Medium | `{{RECOMMENDED_ACTION}}` | `{{EXPOSURE_ADDRESSED}}` |
