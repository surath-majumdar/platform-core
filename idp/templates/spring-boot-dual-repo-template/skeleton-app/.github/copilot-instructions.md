# Project conventions for AI assistants (shipped by the IDP template)

This is a governed Spring Boot 3 service (Java 21, Maven). Follow these rules whenever you write or change code.

## Every endpoint needs a test
- When an endpoint is added or changed in `src/main/java`, create or update its test in `src/test/java` in the same package.
- One test class per endpoint, named `<Name>EndpointTest` (e.g. `/api/hi` -> `HiEndpointTest`).
- Use `src/test/java/com/example/demo/HelloEndpointTest.java` as the reference pattern: `@SpringBootTest`, `@AutoConfigureMockMvc`, `MockMvc`, `jsonPath`.
- Give the class `@DisplayName("<METHOD> <path>")` and every test a readable `@DisplayName`, so `make test` output is self-explanatory.

## What each endpoint test must check
1. HTTP status (200 for the happy path) and JSON content type.
2. Governance metadata: `service`, `costCenter`, `status` with their exact values.
3. The endpoint's own business fields (e.g. `message`) with exact expected values.
4. For endpoints with input (path variables, query params, request bodies): one valid case and at least one invalid case (expect 4xx).

## Do not
- Do not edit `EndpointContractTest.java`; it is owned by the platform team.
- Do not weaken or delete an existing assertion to make a test pass. If behaviour changed on purpose, update the expected value and say so.
- Do not add test dependencies beyond `spring-boot-starter-test` without asking.

Run `make test` to verify.
