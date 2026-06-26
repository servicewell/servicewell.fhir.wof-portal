This page describes a set of intentional design choices in the portal API and clarifies a few current limitations that affect client implementations.

- **Determining Whether an Appointment Is Upcoming or Historical**

The API does not expose a dedicated flag indicating whether an appointment is upcoming or historical.

The client application is expected to determine this by comparing the appointment's date and time values with the current date and time.

- **Treatment Name in Appointment Responses**

When retrieving appointments using `Appointment?healthcareService=HealthcareService/{clinicId}`, the treatment name is currently not always available in the response. This is the result of an earlier external limitation. 

- **Excluding Cancelled Appointments from Patient-Facing Results**

Cancelled appointments cannot currently be retrieved through the patient-facing appointment query.

This is a deliberate design choice. The API currently filters out appointments that are no longer considered active for the patient. When a patient cancels an appointment, that slot becomes available again and is therefore no longer returned as part of the patient's active bookings.

The main reason for this choice is to avoid exposing an excessive number of irrelevant booking changes to the end user. In many source systems, practitioners frequently make internal scheduling adjustments that never become meaningful customer-facing events. In addition, some systems represent a rescheduling event as a cancellation followed by a new booking. Because the portal integrates with multiple practice management systems, and because those systems do not always handle cancelled appointments consistently, the API deliberately applies a conservative and simplified model for patient-facing booking history.

- **Updating Contact Details During Booking**

If a different phone number or email address is submitted as part of a booking, those changes do not affect the identity claims provided through SSO.

This is intentional. Identity claims originate from external identity providers and are not modified by the portal. However, when supported by the source system, the patient's contact details can be updated in the booking request and can then be retrieved through the `GET Patient`.

- **Session Lifetime and Refresh Tokens for End-User Login**

Refresh tokens are currently not enabled for this end-user login flow.

This is an intentional design choice to keep the booking experience and client integration simpler and more robust. In this context, most users are expected to complete booking-related actions well within the access token lifetime (currently up to 30 minutes). Enabling refresh tokens would add implementation and operational complexity (for example secure token storage, token rotation handling, and refresh failure paths) while the client still needs to handle eventual session expiration and re-authentication.

The current callback behavior (`refresh_expires_in: 0` and no `refresh_token`) reflects this configuration.

Recommended client behavior is to treat the access token as short-lived, validate expiration before API calls, and trigger a new login when the token is missing, invalid, expired, or close to expiry. Silent renew in an iframe is not recommended unless there is a clear product need, since modern browser restrictions and BankID-style authentication flows can make this approach fragile.

If there is a concrete need for longer user sessions, refresh token support can be evaluated together with identity provider behavior and constraints.

- **Client Behavior**

When retrieving patient data, the personal identity number should not be sent as a request parameter. That information is already available within the token scope and should not be unnecessarily exposed in the request.
