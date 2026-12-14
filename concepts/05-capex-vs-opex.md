# CapEx vs OpEx — and the consumption-based model

> CapEx is paying up front for things you own, like servers; OpEx is paying regularly for services as you use them. The cloud moves IT spending from CapEx to OpEx, with a consumption-based model: pay only for what you use, when you use it.

## Why it matters

With on-premises IT, a company decides years ahead how much hardware it needs and pays for it all at once. If it guesses too high, money sits in idle servers; too low, and the business runs short until new hardware arrives. The cloud removes the big up-front bet: you rent capacity month by month, so spending follows actual use. This is one of the main business reasons companies move to the cloud — and the reason cost control becomes a daily habit instead of a yearly purchase.

## The two kinds of spending

![CapEx versus OpEx: when the money leaves](images/capex-vs-opex.svg)

| | **CapEx** — capital expenditure | **OpEx** — operational expenditure |
|---|---|---|
| What you pay for | Physical things you **own**: servers, storage, network gear, a datacenter building | **Services** you use: cloud resources, software subscriptions, utilities |
| When you pay | Up front, in a large amount | Regularly (monthly), in smaller amounts |
| Size of bill | Fixed — set by what you bought | Variable — rises and falls with use |
| Planning | Guess future needs years ahead | Adjust as needs change |
| Accounting (in general) | Value is spread over the asset's useful life | Counted in the period it's spent |
| Example | Buying 10 servers for a new datacenter | Azure VMs billed per hour of use |

How each is taxed and recorded depends on the country and the company's accountants — for AZ-900, the point is **up-front ownership vs pay-as-you-use**.

## Why buying in advance wastes money

![Buying capacity in advance versus renting what you need](images/capex-vs-opex-capacity.svg)

- **On-premises (left):** you buy for the peak you expect. Most of the time, part of that capacity sits **unused** (amber) — already paid for. When demand outgrows it, you're **short** (red) until more servers are bought and installed.
- **Cloud (right):** you add or remove resources as demand changes, so you pay for close to what you use — see [elasticity](09-elasticity.md).

## The consumption-based model

Cloud billing is **consumption-based**: you're charged for what you actually consume — VM hours, GB stored, data sent out — with:

- **No up-front cost** — start without buying anything
- **No wasted capacity** — stop paying when you delete or stop resources
- **Pay for extra only when you need it** — scale up for a busy period, scale back afterwards
- **Predictable when you want it** — reservations and savings plans trade a 1- or 3-year commitment for a lower rate; still OpEx, but planned

The flip side: a forgotten resource keeps charging. Budgets, alerts and Cost Management (Phase 6) are how you keep OpEx under control.

## Where I've seen it in this lab

| Idea | In this lab |
|---|---|
| Pay only for use | Step 5: a B1s VM costs $0.0132/hour — about **$0.26 for 20 hours** of lab use vs **$9.64** if left on all month |
| No up-front cost | The whole lab started with no hardware purchase — only a laptop I already owned |
| Forgotten resources keep charging | `teardown.sh` at the end of every session; `check-tags.sh` so nothing untagged is missed |
| Keeping OpEx under control | `budget-lab-monthly`: $10 budget with alerts at 50/80/100 % (emails only — it doesn't stop resources) |
| Commitment discounts | Step 5: the pricing calculator's 1-year reserved price vs pay-as-you-go |

## Common confusions

- **OpEx isn't automatically cheaper.** It's cheaper when usage changes or is low. A workload that runs flat-out 24/7 for years may cost less with reservations — or even on-premises; that's what [TCO](06-tco.md) comparisons are for.
- **Reserved instances are not CapEx.** You don't own anything; you commit to pay for usage at a lower rate.
- **"Consumption-based" doesn't mean "free when idle".** A *stopped* VM still pays for its disk; only *deleted* resources stop charging completely.
- **Moving to the cloud doesn't remove all CapEx.** Laptops, office networks and on-premises systems that stay (see [hybrid](04-deployment-models.md)) are still bought up front.

## Related

[TCO](06-tco.md) · [Cloud computing](01-cloud-computing.md) · [Elasticity](09-elasticity.md) · [Scalability](08-scalability.md) · [Deployment models](04-deployment-models.md)