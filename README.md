# Market Us

Small business marketing workspace for marketus.co.uk.

Phase 1: dashboard, social account connection architecture, campaign composer. Planned: email, WordPress, design, billing.

## Development

Node.js 22+. Run `npm install` then `npm run dev`.

This initial prototype does not authenticate users or publish posts. No provider credentials are required or stored. Do not deploy as a production service.

## Social integration design

Use official provider OAuth flows, server-side token exchange, encrypted token storage, workspace-scoped authorization, and a durable publishing queue. Provider-specific permissions and app review are required. Never request social account passwords. See docs/social.md.
