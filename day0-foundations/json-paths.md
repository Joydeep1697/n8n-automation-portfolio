# JSON path practice

This is the kind of payload a lead form or CRM webhook sends you. Write the path to each value **before** opening the answers. In n8n you would write the same path after `$json.` inside `{{ }}`.

```json
{
  "event": "lead.created",
  "received_at": "2026-12-13T09:41:07+05:30",
  "lead": {
    "id": "LD-20931",
    "source": "instagram_ad",
    "customer": {
      "name": "Priya Sharma",
      "phones": ["+919810000001", "+911141000002"],
      "email": null,
      "city": "Noida"
    },
    "interest": {
      "course": "JEE 2028 Foundation",
      "batch_preferences": [
        { "slot": "weekday_evening", "rank": 1 },
        { "slot": "weekend_morning", "rank": 2 }
      ],
      "budget_inr": 85000
    },
    "tags": ["hot", "fee-query"],
    "consent": { "whatsapp": true, "email": false }
  }
}
```

1. The customer's name
2. The first phone number
3. The second batch preference's slot
4. The budget
5. Whether WhatsApp consent was given
6. The last tag
7. The email (what do you get, and how is that different from a key that does not exist?)
8. How many batch preferences there are

<details>
<summary>Answers</summary>

1. `lead.customer.name` → `{{ $json.lead.customer.name }}`
2. `lead.customer.phones[0]`
3. `lead.interest.batch_preferences[1].slot` → `"weekend_morning"`
4. `lead.interest.budget_inr` → `85000` (a number, not a string: compare with `>`, not text)
5. `lead.consent.whatsapp` → `true` (boolean)
6. `lead.tags[lead.tags.length - 1]` → in n8n `{{ $json.lead.tags.last() }}`
7. `lead.customer.email` → `null`. The key exists but is empty. A missing key such as `lead.customer.pincode` gives `undefined`. Check both with `{{ $json.lead.customer.email ?? 'no email' }}`.
8. `lead.interest.batch_preferences.length` → `2`

</details>
