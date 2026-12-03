# Day 2 – Grounding Lab (Ungrounded vs Grounded)

**Prompt Template:** NovaHome Warranty Policy Check (Flex)

## 1. Ungrounded Output (No Policy Context)
- **Prompt:** What is NovaHome's warranty policy?
- **Result:** I do not have specific information about NovaHome’s warranty policy. Please provide the warranty text or a link to the policy. I will summarize the coverage, exclusions, claim procedures, warranty periods, and any required maintenance or registration steps.
Thank you for your time and responsiveness.
- **Observation:** Without company data, the LLM either refuses or guesses generic warranty terms (hallucination risk).

## 2. Grounded Output (With Policy Context)
- **Result:** NovaHome provides a 2-year comprehensive parts and labor warranty on all major home appliances (refrigerators, ACs, washing machines) from the date of delivery. Warranty claims require customer identity verification by registered email and order number and explicit customer confirmation before submitting a claim. Physical damage and unauthorized repairs are excluded.
- **Observation:** Grounding with NovaHome's exact policy produced an accurate, verifiable answer covering the 2-year coverage, identity verification, confirmation step, and exclusions.