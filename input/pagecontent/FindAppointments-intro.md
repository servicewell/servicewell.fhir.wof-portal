**Usage Scenarios**

- New Booking
Call $find with the desired search parameters to search for available slots.

- Rescheduling (Supports time change only)
When a patient wants to change the time of an existing appointment:
1. The client MUST preserve the `healthcareService`, `ActivityDefinition`, and `practitionerRole` from the existing appointment
2. Call $find with the existing `Appointment/{id}` in the `appointment` parameter, and include the preserved values from the original appointment in the request parameters
3. When the client finds a new suitable appointment, call $book with the new Appointment details
**Important:** The booked Appointment returned by the operation may have a new `id`. Update your local reference after the booking succeeds.




#### Important Limitations

**Changing Treatment/Clinic/Practitioner:** This operation does not support changing attributes other than the appointment time. To change treatment type, clinic location, or practitioner:
- Treat this as a cancellation of the existing appointment followed by a new booking
- Do NOT use the rescheduling flow (appointment parameter) for these scenarios