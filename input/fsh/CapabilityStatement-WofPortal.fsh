Instance: WOFPortalCapabilityStatement
InstanceOf: CapabilityStatement
Usage: #definition
* status = #active
* experimental = false
* publisher = "Service Well AB"
* name = "WOFPortalCapabilityStatement"
* title = "WOF Portal Capability Statement"
* date = "2026-02-02T12:00:00+00:00"
* description = "This CapabilityStatement defines the canonical domain model and API principles of the **WOF Portal** owned and operated by Service Well AB."
* purpose = """

**IHE Scheduling:** This server instantiates *IHE.Scheduling.server* (v1.0.0).

## Layering principle
- **WOF Connect** defines vendor-facing interoperability contracts.
- **WOF Portal** builds on WOF Connect to provide a single, enriched, canonical API.

## Domain separation principles
- **ActivityDefinition** represents a shared service concept and SHALL be identified by code, not by resource id.
- **HealthcareService** represents where care is performed.
- **BillingOrganization** represents financial responsibility and is independent of service location.
- **PractitionerRole** represents a practitioner acting in a specific operational and financial context.

## Many-to-many relationships are intentional
- A HealthcareService MAY be associated with multiple BillingOrganizations.
- A BillingOrganization MAY provide services at multiple HealthcareServices.
- A Practitioner MAY have multiple PractitionerRoles across services and billing contexts.

## Offer and availability principles
- **Offer** represents a computed, context-specific view combining ActivityDefinition,
    HealthcareService, and PractitionerRole.
- Offer is intended for presentation and selection, not for scheduling.
- Actual bookability requires downstream slot or availability checks.

## Integration principle
- External systems integrate with the platform by implementing **WOF Connect**.
- WOF Portal APIs MAY return enriched and aggregated views not available in WOF Connect.

This CapabilityStatement documents the canonical behavior of the WOF Portal API.

## Client interaction overview
The following diagram illustrates outbound API calls from a patient-facing client
to the WOF Portal Proxy. It represents actual usage patterns and supported interactions.

Theres currently two domains for our dev-api:  
```
- **api.wellonfhir.se/{{tenant}}/1.0/R4**      - Swedish developmnent environment
- **api-no.wellonfhir.se/{{tenant}}/1.0/R4**   - Norwegian development environment
```

<small> tenant is a stable identifier for the organization</small>

Both Requires [authentication](./get-started.html#authentication-and-security)


Client → WOF-PORTAL:

<style>
    .mermaid {
        min-height: 640px;
        width: 100%;
        max-width: 1600px;
        margin: 0 auto;
    }

    .mermaid svg {
        width: 100%;
        height: auto;
    }
</style>

```mermaid
%%{init: {'theme':'neutral','securityLevel':'loose','fontFamily':'Inter, Arial, sans-serif','sequence': {'diagramMarginX': 30, 'diagramMarginY': 20, 'actorMargin': 220, 'width': 180, 'messageMargin': 32, 'mirrorActors': false, 'wrap': true}}}%%sequenceDiagram
    participant Client as Scheduling Client
    participant Auth as Auth Endpoint
    participant Portal as WOF Portal API

    Note over Client,Portal: base = {{baseUrl}}/{{tenant}}/{{apiVersion}}/R4

    %% System token (from DemoOris.rest)
    Client ->> Auth: POST {{base}}/auth/system-token
    Note over Client,Auth: Header: X-ApiKey {{apiKey}}
    Auth -->> Client: access_token (system)

    %% HealthcareService
    Client ->> Portal: GET {{base}}/fhir/HealthcareService
    Client ->> Portal: GET {{base}}/fhir/HealthcareService/{{healthcareServiceId}}
    Client ->> Portal: GET {{base}}/fhir/HealthcareService/{{healthcareServiceId}}/$get-offers-context<br/>?includeActivityDefinitionPortal={{boolean}}<br/>&includePractitionerRolePortal={{boolean}}

    %% Root operation
    Client ->> Portal: GET {{base}}/fhir/$get-offers-context<br/>?includeActivityDefinitionPortal={{boolean}}<br/>&includeHealthcareServicePortal={{boolean}}<br/>&includePractitionerRolePortal={{boolean}}

    %% ActivityDefinition
    Client ->> Portal: GET {{base}}/fhir/ActivityDefinition
    Client ->> Portal: GET {{base}}/fhir/ActivityDefinition/{{activityDefinitionId}}
    Client ->> Portal: GET {{base}}/fhir/ActivityDefinition/{{activityDefinitionId}}/$get-offers-context<br/>?includeActivityDefinitionPortal={{boolean}}<br/>&includeHealthcareServicePortal={{boolean}}<br/>&includePractitionerRolePortal={{boolean}}
    Client ->> Portal: GET {{base}}/fhir/ActivityDefinition/{{activityDefinitionId}}/$get-offers-context

    %% PractitionerRole
    Client ->> Portal: GET {{base}}/fhir/PractitionerRole
    Client ->> Portal: GET {{base}}/fhir/PractitionerRole/{{practitionerRoleId}}
    Client ->> Portal: GET {{base}}/fhir/PractitionerRole/{{practitionerRoleId}}/$get-offers-context<br/>?includeActivityDefinitionPortal={{boolean}}<br/>&includeHealthcareServicePortal={{boolean}}<br/>&includePractitionerRolePortal={{boolean}}

    %% Catalog resources
    Client ->> Portal: GET {{base}}/fhir/Location
    Client ->> Portal: GET {{base}}/fhir/Organization

    %% IHE Scheduling find 
    Client ->> Portal: GET {{base}}/fhir/Appointment/$find<br/>?start={{find_start}}&end={{find_end}}<br/>&visit-type={{visitTypeSystem}}|{{visitTypeCode}}<br/>&healthcareService=HealthcareService/{{healthcareServiceId}}<br/>&practitionerRole=PractitionerRole/{{practitionerRoleId}}
```

This diagram is informational and documents expected client usage.
It does not expand or modify the formal FHIR conformance rules.
"""

* kind = #capability
* software.name = "WOF Portal"
* fhirVersion = #4.0.1
* format[+] = #json
* format[+] = #xml

* instantiates[+] = "https://profiles.ihe.net/ITI/Scheduling/CapabilityStatement/IHE.Scheduling.server|1.0.0"


// Declare the core resources that define the WOF Portal domain
* rest.mode = #server

* rest.resource[+].type = #ActivityDefinition
* rest.resource[=].supportedProfile[+] = Canonical(ActivityDefinitionPortal)
* rest.resource[=].documentation = """
Represents what the patient is booking. Use `serviceTypeId` code (not resource id) as the stable identity.  
Read-only; maintained by the platform. Use `title` for UI display — `code.coding.display` is absent by design.  
Use `$get-offers-context` on this resource to find available clinics and practitioners for a chosen service.
"""
* rest.resource[=].interaction[+].code = #read
* rest.resource[=].interaction[+].code = #search-type
* rest.resource[=].operation[+].name = "get-offers-context"
* rest.resource[=].operation[=].definition = Canonical(GetOffersContext)
* rest.resource[=].operation[=].documentation = """Returns which clinics and practitioners offer the specified service.  
 Invoked as `[base]/ActivityDefinition/[id]/$get-offers-context`."""



* rest.resource[+].type = #HealthcareService
* rest.resource[=].supportedProfile = Canonical(HealthcareServicePortal)
* rest.resource[=].documentation = """Represents where services are performed.  
`availableTime` is display-only; actual slot availability is found by using the `$find`-operation.  
Use `$get-offers-context` on this resource to find available services and practitioners for a chosen clinic.
"""
* rest.resource[=].interaction[+].code = #read
* rest.resource[=].interaction[+].code = #search-type
* rest.resource[=].operation[+].name = "get-offers-context"
* rest.resource[=].operation[=].definition = Canonical(GetOffersContext)
* rest.resource[=].operation[=].documentation = """
Narrows the offer bundle to offerings available at this specific clinic.  
Invoked as `[base]/HealthcareService/[id]/$get-offers-context`.
"""


* rest.resource[+].type = #PractitionerRole
* rest.resource[=].supportedProfile = Canonical(PractitionerRolePortal)
* rest.resource[=].documentation = """
Represents practitioners acting in specific operational and financial contexts.  
`practitioner` and `organization` are identifier-only — neither `Practitioner` nor `BillingOrganization` is a standalone API resource; do not attempt to resolve their references.   
A practitioner MAY have multiple roles across clinics — each is an independent bookable context.   
Use the `service` search parameter to scope queries to a specific clinic.  
Photo is available via the `binaryReference` extension on a contained Binary.
"""
* rest.resource[=].interaction[+].code = #read
* rest.resource[=].interaction[+].code = #search-type
* rest.resource[=].searchParam[+].name = "service"
* rest.resource[=].searchParam[=].type = #reference
* rest.resource[=].searchParam[=].documentation = """Filter by associated HealthcareService.  
 Use to scope PractitionerRole queries to a specific clinic."""
* rest.resource[=].operation[+].name = "get-offers-context"
* rest.resource[=].operation[=].definition = Canonical(GetOffersContext)
* rest.resource[=].operation[=].documentation = "Invoked as `[base]/PractitionerRole/[id]/$get-offers-context`."

* rest.resource[+].type = #Patient
* rest.resource[=].supportedProfile[+] = Canonical(PortalPatient)
* rest.resource[=].supportedProfile[+] = "http://hl7.se/fhir/ig/base/StructureDefinition/SEBasePatient"
* rest.resource[=].documentation = """
Used both as a lookup resource (pre-populate booking forms by personal number) and as input to `$book`.  
`healthcareService` MUST always be provided when searching — unscoped patient lookup is not supported.
"""
* rest.resource[=].interaction[+].code = #read
* rest.resource[=].interaction[+].code = #search-type
* rest.resource[=].extension[+].url = "http://hl7.org/fhir/StructureDefinition/capabilitystatement-search-parameter-combination"
* rest.resource[=].extension[=].extension[+].url = "required"
* rest.resource[=].extension[=].extension[=].valueString = "healthcareService"
* rest.resource[=].searchParam[+].name = "identifier"
* rest.resource[=].searchParam[=].type = #token
* rest.resource[=].searchParam[=].documentation = "Search by personal number using `system|value`."
* rest.resource[=].searchParam[+].name = "healthcareService"
* rest.resource[=].searchParam[=].type = #reference
* rest.resource[=].searchParam[=].documentation = """**Must be provided.**  
Filter patients by associated HealthcareService endpoint."""


* rest.resource[+].type = #Organization
* rest.resource[=].supportedProfile[+] = Canonical(ServiceProviderPortal)
* rest.resource[=].documentation = """
Covers two roles: **ServiceProvider** (tenant owning the clinic structure) and **BillingOrganization** (financial responsibility per appointment).  
Not a browsable catalog — resolve by id or identifier following references from other resources.  
`BillingOrganization` is never a standalone API resource; it is embedded by identifier in PractitionerRole only.  
Tenant-level branding and settings are available via extensions on ServiceProvider.
"""

* rest.resource[=].interaction[+].code = #read
* rest.resource[=].interaction[+].code = #search-type

* rest.resource[=].searchParam[+].name = "_id"
* rest.resource[=].searchParam[=].type = #token
* rest.resource[=].searchParam[=].documentation = "Search by Organization resource id."
* rest.resource[=].searchParam[+].name = "identifier"
* rest.resource[=].searchParam[=].type = #token
* rest.resource[=].searchParam[=].documentation = "Search by organization number using system|value."

* rest.resource[+].type = #Appointment
* rest.resource[=].supportedProfile[+] = Canonical(PortalAppointment)
* rest.resource[=].supportedProfile[+] = Canonical(PortalAvailableAppointment)
* rest.resource[=].documentation = """
Two profiles: `PortalAvailableAppointment` (status `proposed`, returned by `$find`) and `PortalAppointment` (booked/cancelled, used with `$book` and for appointment history).

Suggested scheduling flow: `$get-offers-context` → `$find` → `$book`.

- Always retrieve slots via `$find` before booking — the `slot-id` from `PortalAvailableAppointment` is required by `$book`.  
- Changing clinic, treatment, or practitioner requires cancel + rebook; modification is not supported for those fields.  
- Patient is referenced by identifier only — `Appointment.participant` carries a personal number, not a resolvable reference.  
- If `isOnline` is false, `offlineReason` shall be present.  
"""
* rest.resource[=].interaction[+].code = #read
* rest.resource[=].interaction[+].code = #search-type
* rest.resource[=].searchParam[+].name = "actor"
* rest.resource[=].searchParam[=].type = #reference
* rest.resource[=].searchParam[=].documentation = "Filter by participant actor, e.g. `HealthcareService/{id}`, to retrieve appointments at a specific clinic."
* rest.resource[=].operation[+].name = "find"
* rest.resource[=].operation[=].definition = Canonical(FindAppointments)
* rest.resource[=].operation[=].documentation = "Returns `PortalAvailableAppointment` resources. The `slot-id` on each result is the token required by `$book`. Invoked as `[base]/Appointment/$find`."
* rest.resource[=].operation[+].name = "book"
* rest.resource[=].operation[=].definition = Canonical(BookAppointment)
* rest.resource[=].operation[=].documentation = """
Single entry point for create (`pending`), modify (`booked`), and cancel (`cancelled`) — intent is set by `Appointment.status`.  
Returns a Bundle with the resulting `PortalAppointment` on success, or an `OperationOutcome` on error.  
Invoked as `[base]/Appointment/$book`.
"""

* rest.resource[+].type = #Location
* rest.resource[=].documentation = """
Represents a `LocationArea` — a named grouping used to filter clinics geographically in the UI.  
Not a physical address resource; addresses are contained in `HealthcareService`. Use `physical-type` to retrieve areas.  
Pass as the `location` parameter in `$find` to restrict results to clinics within an area.  
Respect `sortKey` for consistent display ordering.
"""
* rest.resource[=].interaction[+].code = #search-type
* rest.resource[=].searchParam[+].name = "physical-type"
* rest.resource[=].searchParam[=].type = #token
* rest.resource[=].searchParam[=].documentation = "Filter to area-type locations using WOF PhysicalType value set codes."

// Declare canonical operations exposed by WOF Portal
* rest.operation[+].name = "getOffersContext"
* rest.operation[=].definition = Canonical(GetOffersContext)
* rest.operation[=].documentation = """
Returns a `BundleOffersContextPortal` for UI rendering (what/who/where) — not slot availability.  
Use `include*` flags to limit which resource types are returned. Always follow up with `$find` for actual availability.  
Invoked as `[base]/$get-offers-context`.
"""



// // ------------------------------
// // REST #1: Portal-scoped API (portal/fhir/*)
// // ------------------------------
// * rest[+].mode = #server
// * rest[=].documentation = """
// Portal-scoped resources are resolved via portal/fhir/* and are used for
// catalog/context reads and navigation from the patient client.
// """

// // ------------------------------
// // REST #2: Endpoint-scoped API ({endpointId}/fhir/*)
// // ------------------------------
// * rest[+].mode = #server
// * rest[=].documentation = """
// Endpoint-scoped resources are resolved via {endpointId}/fhir/* and are used for
// patient context and IHE scheduling flows (find/book).
// """

// // Patient - (client calls endpoint-specific Patient; list vs read varies by implementation)
// * rest[=].resource[+].type = #Patient
// * rest[=].resource[=].documentation = "Endpoint-scoped Patient access used by the patient client. Supported interactions: read and/or search depending on endpoint."
// * rest[=].resource[=].interaction[+].code = #read
// * rest[=].resource[=].interaction[+].code = #search-type

// // Appointment - list/get + actor filter + IHE Scheduling operations ($find / $book)
// * rest[=].resource[+].type = #Appointment
// * rest[=].resource[=].documentation = """
// Endpoint-scoped Appointment access. Supported interactions: read, search.
// Supports filtering by actor (e.g., HealthcareService/{id}).
// Provides scheduling operations for search and booking.
// """
// * rest[=].resource[=].interaction[+].code = #read
// * rest[=].resource[=].interaction[+].code = #search-type
// * rest[=].resource[=].searchParam[+].name = "actor"
// * rest[=].resource[=].searchParam[=].type = #reference
// * rest[=].resource[=].searchParam[=].documentation = "Filter appointments by participant actor (e.g., HealthcareService/{id})."

// // Declare operations used by the client (resource-level ops)
// * rest[=].resource[=].operation[+].name = "find"
// * rest[=].resource[=].operation[=].definition = Canonical(OperationDefinition/Appointment-find)
// * rest[=].resource[=].operation[=].documentation = "Search for appointments/time proposals using $find (IHE Scheduling flow)."

// * rest[=].resource[=].operation[+].name = "book"
// * rest[=].resource[=].operation[=].definition = Canonical(OperationDefinition/Appointment-book)
// * rest[=].resource[=].operation[=].documentation = "Book an appointment using $book (IHE Scheduling flow)."


