# Stacks Savings Circles

A digital implementation of traditional rotating savings and credit associations (ROSCAs/Chamas/Tontines) on the Stacks blockchain. This platform enables groups to pool funds and distribute payouts to members on a rotating basis.

## Features

- **Group Formation**: Create savings circles with customizable terms
- **Automated Rotation**: Fair distribution of pooled funds to members
- **Transparent Tracking**: All contributions and payouts are on-chain
- **Flexible Terms**: Configurable contribution amounts and payout schedules
- **Member Management**: Join existing groups or create new ones

## How It Works

1. **Group Creation**: A member creates a savings group with defined terms
2. **Member Recruitment**: Others join until the group reaches capacity
3. **Regular Contributions**: Members contribute fixed amounts periodically
4. **Rotating Payouts**: Each member receives the full pool once per cycle
5. **Cycle Completion**: Process repeats until all members have received payouts

## Smart Contract Functions

### Public Functions
- `create-group(name, contribution-amount, max-members, payout-frequency)` - Create new savings group
- `join-group(group-id)` - Join existing group
- `contribute(group-id)` - Make periodic contribution
- `process-payout(group-id)` - Distribute payout to next member

### Read-Only Functions
- `get-group(group-id)` - Get group details
- `get-member-info(group-id, member)` - Get member contribution history
- `get-total-groups()` - Get total number of groups created

## Installation & Testing
```bash
git clone <repository>
cd stacks-savings-circles
clarinet check
clarinet test
```

## Usage

Traditional savings groups digitized with blockchain transparency and automation. Perfect for communities wanting to save together with guaranteed payouts.

## License

MIT License