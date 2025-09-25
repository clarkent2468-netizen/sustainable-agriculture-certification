# Sustainable Agriculture Certification

This project implements a blockchain solution designed to manage sustainable agriculture certifications with comprehensive audit tracking and market access coordination.

## Key Features

- Farm registration system with location and size tracking
- Automated audit scoring with compliance thresholds (80+ for approval)
- Certificate lifecycle management including issuance and revocation
- Market access control based on certification status

## Technical Notes

The contract uses block-height for timestamping all activities, from farm registration to certificate expiry dates. Auditor approval logic automatically determines certification eligibility based on compliance scores. Only the contract owner can conduct audits and issue certificates, maintaining certification integrity while allowing open farm registration.

Built with scalability in mind using separate maps for different entity types (farms, certificates, audits, market access) with auto-incrementing identifiers.
