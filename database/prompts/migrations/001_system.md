Migration Name: 001_system

Module: Core System References

Tables to Generate:
- countries
- cities
- currencies
- languages
- timezones
- app_settings
- system_settings

Business Rules:
- Reference data must support active/inactive state.
- Cities must belong to a country.
- Codes and names must be unique where applicable.

Expected Output:
- One complete migration SQL file for system reference tables.
