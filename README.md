
A decentralized platform for rewarding verified community service work with blockchain-based tokens, built on Stacks using Clarity smart contracts.

## 📋 Overview

ServeCoin transforms community service by creating a transparent, verifiable, and rewarding system for public service work. Citizens can register community service activities, have them verified by authorized validators, and receive token rewards that can be used within the community ecosystem.

## 🏗️ Architecture

The ServeCoin platform consists of two main smart contracts:

### 1. Service Registry Contract (`service-registry.clar`)
- **Service Registration**: Citizens register community service activities
- **Validator Management**: Authorized validators verify service completion
- **Activity Tracking**: Comprehensive logging of all service activities
- **Verification System**: Multi-step verification process for service validation
- **Impact Measurement**: Track community impact metrics

### 2. Token Rewards Contract (`token-rewards.clar`)
- **Token Management**: Mint and distribute ServeCoin tokens
- **Reward Calculation**: Automatic reward calculation based on service type and duration
- **Token Balance Tracking**: Maintain user token balances and transaction history
- **Redemption System**: Allow token redemption for community benefits
- **Treasury Management**: Control token supply and community fund distribution

## 🚀 Features

### Core Functionality
- **Service Registration**: Easy registration of community service activities
- **Verification Process**: Multi-validator verification system
- **Automatic Rewards**: Token rewards based on verified service hours
- **Impact Tracking**: Measure and track community impact metrics
- **Transparent Records**: Immutable blockchain record of all service activities

### Service Types Supported
- **Environmental Services**: Park cleanup, tree planting, recycling drives
- **Community Support**: Food banks, elderly care, tutoring programs  
- **Infrastructure**: Road maintenance, public space improvements
- **Emergency Response**: Disaster relief, first aid, community safety
- **Education**: Teaching, workshops, skill sharing programs
- **Digital Services**: Technology support, digital literacy programs

## 📁 Project Structure

```
serve-coin/
├── contracts/
│   ├── service-registry.clar    # Service registration and verification
│   └── token-rewards.clar       # Token management and rewards
├── tests/
│   ├── service-registry_test.ts # Service registry tests
│   └── token-rewards_test.ts    # Token rewards tests
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml               # Project configuration
├── package.json               # Node.js dependencies
└── README.md                  # This file
```

## 🛠️ Setup & Development

### Prerequisites
- [Clarinet](https://docs.hiro.so/clarinet) installed
- Node.js 16+ for testing

### Installation
```bash
# Navigate to project
cd serve-coin

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Development Workflow
1. Modify contracts in `contracts/` directory
2. Run `clarinet check` to validate syntax
3. Write tests in `tests/` directory
4. Run `clarinet test` to execute test suite
5. Deploy using `clarinet deployment` commands

## 📊 Contract Functions

### Service Registry Functions
- `register-service-activity` - Register new community service
- `verify-service` - Validators verify completed service
- `register-validator` - Register new service validators
- `get-service-info` - Retrieve service activity details
- `get-user-services` - Get all services by a user
- `get-validator-info` - Retrieve validator information

### Token Rewards Functions
- `claim-reward` - Claim tokens for verified service
- `transfer-tokens` - Transfer tokens between users
- `redeem-tokens` - Redeem tokens for community benefits
- `get-token-balance` - Check user's token balance
- `get-reward-rate` - Get current reward rates
- `mint-tokens` - Admin function to mint new tokens

## 💡 Use Cases

### For Citizens
- **Service Registration**: Register volunteer work and community service
- **Earn Rewards**: Receive tokens for verified community contributions
- **Build Reputation**: Create a verifiable record of community involvement
- **Access Benefits**: Use tokens for community services and benefits

### For Validators
- **Verify Services**: Validate the authenticity of registered service work
- **Ensure Quality**: Maintain standards for community service verification
- **Earn Recognition**: Build reputation as trusted community validators
- **Support Community**: Help maintain integrity of the reward system

### For Communities
- **Incentivize Service**: Encourage community participation through rewards
- **Track Impact**: Measure and analyze community service contributions
- **Allocate Resources**: Direct community resources to high-impact activities
- **Build Engagement**: Foster stronger community connections and involvement

### For Organizations
- **Partner Programs**: Integrate with existing community service programs
- **Volunteer Management**: Track and reward organizational volunteers
- **Impact Reporting**: Generate transparent impact reports for stakeholders
- **Funding Allocation**: Use verified data for grant and funding decisions

## 🔐 Security Features

- **Validator Authorization**: Only authorized validators can verify services
- **Multi-Signature Verification**: Require multiple validators for large rewards
- **Token Supply Control**: Controlled minting prevents inflation
- **Fraud Prevention**: Built-in mechanisms to detect and prevent gaming
- **Immutable Records**: Blockchain ensures permanent, tamper-proof records

## 🌟 Token Economics

### Reward Structure
- **Basic Community Service**: 10-50 tokens per hour
- **Skilled Services**: 25-100 tokens per hour (teaching, technical support)
- **Leadership Roles**: 50-150 tokens per hour (event organizing, coordination)
- **Emergency Response**: 75-200 tokens per hour (disaster relief, safety)
- **Bonus Multipliers**: Up to 2x for high-impact or urgent community needs

### Token Utility
- **Community Services**: Access to community programs and services
- **Local Business Discounts**: Partner businesses accept tokens for discounts
- **Event Access**: Special community events and workshops
- **Recognition Items**: Community recognition certificates and items
- **Future Governance**: Participate in community decision-making processes

## 📈 Impact Metrics

### Community Metrics
- Total service hours contributed
- Number of active volunteers
- Community projects completed
- Environmental impact measurements
- Social benefit assessments

### Individual Metrics
- Service hours logged
- Token rewards earned
- Community impact score
- Validation success rate
- Redemption activity

## 🔗 Integration Capabilities

### Community Partners
- **Local Government**: Integration with municipal service programs
- **Non-Profits**: Partner with existing charitable organizations
- **Schools**: Student service hour tracking and validation
- **Businesses**: Corporate social responsibility program integration

### Technology Integration
- **Mobile Apps**: Native mobile applications for easy service logging
- **QR Code Verification**: Quick verification using QR code scanning
- **GPS Tracking**: Location-based service verification
- **Photo Documentation**: Visual proof of service completion

## 🧪 Testing & Validation

The project includes comprehensive testing frameworks:
- Unit tests for individual contract functions
- Integration tests for cross-contract workflows
- Validator behavior testing
- Token economics validation
- Security and fraud prevention testing

## 🌍 Community Benefits

### Social Impact
- **Increased Volunteerism**: Incentivize more community participation
- **Improved Services**: Better maintained public spaces and services
- **Stronger Communities**: Build connections between community members
- **Transparent Governance**: Clear records of community contributions

### Economic Benefits
- **Local Economy**: Tokens circulate within local community ecosystem
- **Resource Efficiency**: Better allocation of volunteer resources
- **Cost Savings**: Reduce costs for community maintenance and services
- **Grant Opportunities**: Verified impact data supports funding applications

## 🤝 Stakeholder Benefits

### Citizens
- Recognition for community contributions
- Tangible rewards for volunteer work
- Access to community benefits and services
- Building verifiable reputation and impact

### Local Government
- Increased citizen engagement in public services
- Reduced costs for community maintenance
- Transparent tracking of community initiatives
- Data-driven decision making for resource allocation

### Non-Profit Organizations
- Enhanced volunteer recruitment and retention
- Verified impact metrics for donors and grants
- Improved coordination with other community groups
- Sustainable funding through community token integration

## 🚀 Getting Started

### For Service Providers
1. **Register**: Create an account and complete verification
2. **Log Services**: Register community service activities
3. **Get Verified**: Have services verified by authorized validators
4. **Earn Rewards**: Receive tokens for verified community service
5. **Redeem Benefits**: Use tokens for community services and benefits

### For Validators
1. **Apply**: Submit application to become authorized validator
2. **Training**: Complete validator training and certification
3. **Verify**: Review and verify submitted service activities
4. **Maintain Standards**: Ensure quality and authenticity of verifications

## 📋 Contract Functions Reference

### Service Registry
- `register-service-activity`: Register new community service work
- `verify-service`: Validators confirm service completion
- `register-validator`: Add new authorized validators
- `update-service-status`: Update service activity status
- `get-service-details`: Retrieve comprehensive service information

### Token Rewards
- `calculate-reward`: Determine token reward for service
- `mint-reward-tokens`: Create tokens for verified service
- `transfer-tokens`: Send tokens between community members
- `redeem-for-benefits`: Exchange tokens for community services
- `get-community-stats`: Access community-wide statistics

## 🌟 Future Enhancements

- **NFT Certificates**: Unique certificates for milestone achievements
- **Governance Tokens**: Community voting rights for token holders
- **Cross-Community Exchange**: Inter-community token trading
- **AI Verification**: Machine learning assisted service verification
- **Carbon Credit Integration**: Environmental service carbon credit tracking
- **Corporate Partnerships**: Enterprise integration for CSR programs

## 🤝 Contributing

We welcome contributions to the ServeCoin platform! Please review our contribution guidelines and submit pull requests for improvements, bug fixes, or new features.

## 📄 License

This project is released under the MIT License. See the LICENSE file for detailed terms and conditions.

## 🔗 Links

- [Clarinet Documentation](https://docs.hiro.so/clarinet)
- [Clarity Language Reference](https://docs.stacks.co/clarity)
- [Stacks Blockchain](https://www.stacks.co)
- [Community Service Guidelines](https://example.com/service-guidelines)

---

**ServeCoin** - Rewarding community service through blockchain innovation 🪙🌟