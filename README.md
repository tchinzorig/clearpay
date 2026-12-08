# ClearPay

An independent product portfolio prototype for programmable service-business payments on Base Sepolia. Not affiliated with Coinbase. Testnet only; not audited; do not use real funds.

## Product hypothesis
Small businesses and customers face a trust gap when paying for work. A stablecoin escrow with clear release and refund rules may make payment status more transparent. This is a hypothesis, not a validated finding.

## Run and publish
- Open the project folder and run `python3 -m http.server 8000 --directory docs`, then visit `http://localhost:8000`.
- The interactive demo needs no wallet and simulates invoice creation, funding, delivery, release and refunds. Demo state resets on reload.
- Upload the contents of this folder (not the enclosing folder) to a GitHub repository on `main`. In repository Settings > Pages, select Deploy from a branch, `main`, `/docs`, and Save. GitHub supplies the published URL. No server or secret needed.
- Tests: `node --test test/demo.test.mjs` (seven tests passed in the build environment). `forge test -vv` runs the Solidity tests; compilation and contract tests have not yet been verified. The supplied GitHub Actions workflow runs both.

## Enable testnet transactions
1. Create two dedicated test wallet accounts (merchant/customer); fund with Base Sepolia test ETH for gas and test USDC for the customer. Use official test faucets, never real money. Base Sepolia chain ID: 84532. Confirm the USDC address against Circle's official documentation before deploying: https://developers.circle.com/stablecoins/usdc-contract-addresses .
2. Open https://remix.ethereum.org/ and paste `src/ClearPay.sol` into a new Solidity file. Compile with Solidity 0.8.24. Select the ClearPay contract, connect an injected wallet on Base Sepolia, and deploy using the verified Base Sepolia USDC contract address as the constructor argument. Review all wallet prompts. Do not expose private keys or seed phrases. Alternatively, install Foundry and deploy with a securely configured local signer after running tests.
3. Confirm the deployment on https://sepolia.basescan.org/. Copy the deployed ClearPay address (not the USDC token address) into `CONTRACT_ADDRESS` in `docs/config.mjs`. Commit the change; GitHub Pages republishes it. Never commit secrets.
4. On the site, select Testnet mode, connect the merchant account, create an invoice using the customer's public wallet address, and record the invoice ID and transaction hash. Switch to the customer account and reconnect, open that ID, approve test USDC and fund. Switch back to merchant, reconnect and mark delivered. Switch to customer, reconnect and release. For a separate funded invoice, test the refund path. Verify transaction receipts and balances in the explorer.
5. Add actual contract address, transaction links, test output and research findings to your case study only after verification. The current build has not been deployed or tested onchain; browser integration has not been verified here.

## Architecture and limitations
Static HTML/CSS/JavaScript with an injected EIP-1193 wallet and ethers.js v6 (loaded from a CDN in testnet mode); Solidity 0.8.24; Foundry tests. ERC-20 approval and funding are separate transactions. The contract stores invoice parties, amount, deadline, and status. Project titles are local to the current session; the activity panel is limited to recent RPC logs and receipts. There is no automatic execution, dispute arbitration, authentication beyond wallet signatures, regulatory analysis, or mainnet support. The customer can reclaim funded escrow after expiry; the merchant can refund before or after expiry. Delivery is self-reported. Do not use personal information in test transactions. 

## Product evaluation
Compare plain-language and crypto-native payment terminology in usability tests with consenting users. Track completion rate, task time, comprehension of escrow rules, perceived trust, and failed transactions. No user research or usability results are claimed yet. See `product/brief.md`.
