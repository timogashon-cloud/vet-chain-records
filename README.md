
## Overview

VetChain Records provides a secure, immutable, and transparent way to store and manage pet medical histories and vaccination records on-chain. Pet owners, veterinarians, and authorized clinics can access complete medical histories while maintaining data integrity and ownership.

## Core Features

- **Pet Registration**: Register pets with owner details, breed, species, and birth information
- **Medical Records**: Store comprehensive medical visit records including diagnoses, treatments, and prescriptions
- **Vaccination Tracking**: Maintain vaccination history with dates, types, and upcoming due dates
- **Access Control**: Owner-managed permissions for veterinary clinics to view and update records
- **Record Verification**: Cryptographic proof of record authenticity and timestamp
- **Emergency Information**: Critical allergy and condition data for emergency situations

## Smart Contract Functionality

### Pet Management
- Register new pets with detailed information
- Update pet profile data (weight, microchip, status)
- Transfer ownership between principals

### Medical Records
- Add visit records with diagnosis and treatment details
- Attach prescriptions and medication information
- Record lab results and test data
- Track chronic conditions and ongoing treatments

### Vaccination System
- Log administered vaccines with batch numbers
- Calculate and track next due dates
- Maintain complete immunization history
- Flag overdue vaccinations

### Authorization
- Grant/revoke clinic access to pet records
- Emergency access override for critical situations
- Audit trail of all access and modifications

## Data Structures

The contract maintains several key data maps:
- Pet profiles with owner and basic information
- Medical visit records linked to pets
- Vaccination records with schedule tracking
- Authorized clinic registry per pet
- Emergency contact information

## Security

- Owner-only write permissions for their pets
- Authorized clinic read access with audit logging
- Immutable historical records
- Principal-based authentication

## Use Cases

1. **Multi-Clinic Visits**: Pet owners visiting different clinics can share complete medical history
2. **Breeding Documentation**: Verified health records for breeding programs
3. **Travel Requirements**: Portable vaccination proof for international travel
4. **Insurance Claims**: Transparent medical history for pet insurance providers
5. **Emergency Care**: Quick access to critical medical information

## Getting Started

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Deploy to devnet
clarinet integrate
```

## Contract Functions

### Read-Only Functions
- `get-pet-info`: Retrieve pet profile data
- `get-medical-record`: Fetch specific visit record
- `get-vaccination-record`: Access vaccination details
- `get-vaccination-history`: Complete immunization timeline
- `check-authorization`: Verify clinic access permissions

### Public Functions
- `register-pet`: Create new pet profile
- `add-medical-record`: Log veterinary visit
- `add-vaccination`: Record administered vaccine
- `authorize-clinic`: Grant clinic access
- `revoke-clinic-access`: Remove clinic permissions
- `update-pet-weight`: Modify current weight
- `transfer-pet-ownership`: Change owner principal

## Technical Specifications

- **Language**: Clarity
- **Blockchain**: Stacks
- **Version**: 2.0
- **License**: MIT

## Development

Built with Clarinet CLI for local development and testing. All medical data remains on-chain ensuring permanence and verifiability.
