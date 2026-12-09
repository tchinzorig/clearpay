# ClearPay

**Programmable stablecoin payments for small service businesses.**

[Live product](https://tchinzorig.github.io/clearpay/) · [Base Sepolia smart contract](https://sepolia.basescan.org/address/0x4a100fB2165B6105701E32bBEc33563b65a6e5f8)

An independent educational product portfolio project, built in December 2026. Not affiliated with Coinbase. Testnet only; not audited; never use real funds.

## Product hypothesis

Inspired by the payment, deposit and refund workflows of small window treatment businesses, ClearPay explores whether programmable stablecoin escrow can make payment commitments more transparent to service providers and customers. This is a product hypothesis, not a validated market finding.

## What the MVP does

- Merchants create an invoice with a customer address, amount and deadline.
- Customers approve and deposit test USDC into a Solidity escrow contract.
- Merchants mark the work delivered; customers approve the release of the payment.
- Merchants can refund funded invoices; customers can reclaim funds after the deadline under the contract's rules.
- An interactive demo lets visitors explore the workflow without a wallet; testnet mode submits actual transactions.

## Onchain testing — December 8, 2026 (Pacific time)

Network: Base Sepolia (chain ID 84532).

Escrow: [0x4a100fB2165B6105701E32bBEc33563b65a6e5f8](https://sepolia.basescan.org/address/0x4a100fB2165B6105701E32bBEc33563b65a6e5f8)

Invoice 1: Window Treatment Installation, 5 test USDC.

| Stage | Evidence |
| --- | --- |
| Deployment | Remix deployed contract panel; Blockscout verification reported successful |
| Invoice creation | Invoice 1 displayed in the live app with a confirmed InvoiceCreated event |
| Funding | [BaseScan transaction](https://sepolia.basescan.org/tx/0x6700d42ffc9e8eb9b0be689f4f1f0cb58d543c61acb665de76acc89093012c40); explorer screenshot showed successful transfer of 5 test USDC into escrow |
| Delivery | [BaseScan transaction](https://sepolia.basescan.org/tx/0x881d0e9768d053100139a7272b98244210b6e8a1443ac54be297c7aeeb42f7a7) |
| Release | [BaseScan transaction](https://sepolia.basescan.org/tx/0x9f12fcd8af534bf8a865f2dd57e87d3d6492e0a484dceeac2d46b3c250274070) |

Delivery and release transaction URLs were captured during manual testing; confirm receipt status and the final recipient transfer in the explorer. No real funds were used. Refund testing remains outstanding.

## Technical implementation

Solidity 0.8.24, Remix IDE, MetaMask (EIP-1193), ethers.js v6, vanilla HTML/CSS/JavaScript modules, GitHub Pages, Base Sepolia test ETH (Superchain faucet) and Circle test USDC. Foundry test code is included in the repository, but automated Solidity test results are not yet verified. Seven demo-logic tests passed during development. AI assistance was used to scaffold the prototype and guide implementation; deployment, wallet approvals and manual payment workflow testing were performed by the project owner.

## Run locally

From the repository root, run `python3 -m http.server 8000` and visit http://localhost:8000. Interactive demo mode does not require a wallet. GitHub Pages serves the root of the main branch.

For testnet mode, use two dedicated test wallets funded with test ETH and test USDC (customer). Connect the merchant, create an invoice, then switch to the customer and reconnect to open the invoice by ID and fund it. Switch back to the merchant to mark delivery, and finally reconnect as the customer to release the payment. Review wallet prompts and confirm Base Sepolia before approving any transaction. Never share private keys or seed phrases.

## Product testing observations

This manual walkthrough revealed several onboarding friction points:

- Testnet discovery and fiat-only balance display made it difficult to locate available test ETH.
- Switching MetaMask accounts required explicitly reconnecting to ClearPay and sometimes changing site permissions.
- The activity panel could fail to load historical events from the RPC even when the invoice state loaded correctly.
- Token approval and funding were separate steps, adding complexity to the customer journey.

Next iterations: improve wallet/account-change handling, retain invoice context, surface token balances and network errors, and make transaction history more resilient. Proposed evaluation: compare plain-language and crypto-native terminology using task completion, time on task, comprehension, perceived trust and failed transactions. External usability research and quantitative outcomes have not yet been collected.

## Limitations

Educational prototype, not audited financial software. No production use, mainnet support, dispute arbitration, automated execution, or regulatory assessment. Delivery is self-reported. Project titles are local to the current session; onchain data includes invoice parties, amount, deadline and status. The activity panel is limited by RPC availability. Never put personal information into blockchain transactions.
