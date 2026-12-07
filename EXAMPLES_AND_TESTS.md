# Cognica API Examples and Test Cases

## Example 1: Seller Assistant (Pricing Decision)

### Scenario
A seller needs to decide between two pricing strategies based on customer type, payment method, and seasonal factors.

### API Request
```json
{
  "actionType": "getPrediction",
  "policyInCognicaDPCNL": "NORMALLY sell the product at its high price.\nONLY IF payment is in cash THEN MAYBE sell the product at the lower price.\nIF the buyer is a regular customer THEN sell the product at the lower price.\nIF the buyer can have late delivery THEN sell the product at the lower price.\nIF it is high season THEN ALWAYS sell the product at its high price.",
  "query": "sell the product at the lower price",
  "complementaryOptions": [
    "sell the product at its high price",
    "sell the product at the lower price"
  ],
  "facts": [
    {
      "fact": "payment is in cash",
      "factHold": true
    },
    {
      "fact": "the buyer is a regular customer",
      "factHold": true
    },
    {
      "fact": "it is high season",
      "factHold": false
    }
  ]
}
```

### Expected Response
```json
{
  "hasError": false,
  "cognicaPrediction": "Yes",
  "cognicaSummaryExplanation": "The given fact(s), \"The buyer is a regular customer\" supports the conclusion, \"Sell the product at the lower price\"."
}
```

### Test Cases

#### Test Case 1.1: Regular Customer (Lower Price Recommended)
```json
{
  "facts": [
    {"fact": "payment is in cash", "factHold": false},
    {"fact": "the buyer is a regular customer", "factHold": true},
    {"fact": "it is high season", "factHold": false}
  ]
}
// Expected: cognicaPrediction = "Yes"
```

#### Test Case 1.2: Cash Payment Without Regular Discount (Maybe)
```json
{
  "facts": [
    {"fact": "payment is in cash", "factHold": true},
    {"fact": "the buyer is a regular customer", "factHold": false},
    {"fact": "it is high season", "factHold": false}
  ]
}
// Expected: cognicaPrediction = "Maybe"
```

#### Test Case 1.3: High Season (High Price Mandatory)
```json
{
  "facts": [
    {"fact": "payment is in cash", "factHold": true},
    {"fact": "the buyer is a regular customer", "factHold": true},
    {"fact": "it is high season", "factHold": true}
  ]
}
// Expected: cognicaPrediction = "No"
```

---

## Example 2: Loan Approval Decision

### Scenario
A bank needs to decide whether to approve a loan based on applicant characteristics.

### API Request
```json
{
  "actionType": "getPrediction",
  "policyInCognicaDPCNL": "NORMALLY approve the loan.\nIF credit score is low THEN NEVER approve the loan.\nIF income is stable THEN ALWAYS approve the loan.\nONLY IF employment years < 2 THEN MAYBE approve the loan.\nIF existing debt is high THEN NEVER approve the loan.",
  "query": "approve the loan",
  "complementaryOptions": [
    "approve the loan",
    "reject the loan"
  ],
  "facts": [
    {"fact": "credit score is low", "factHold": false},
    {"fact": "income is stable", "factHold": true},
    {"fact": "employment years < 2", "factHold": false},
    {"fact": "existing debt is high", "factHold": false}
  ]
}
```

### Expected Response
```json
{
  "hasError": false,
  "cognicaPrediction": "Yes",
  "cognicaSummaryExplanation": "The given fact(s), \"Income is stable\" supports the conclusion, \"Approve the loan\"."
}
```

---

## Example 3: Medical Treatment Recommendation

### Scenario
A medical system recommends treatment based on symptoms, test results, and patient history.

### API Request
```json
{
  "actionType": "getPrediction",
  "policyInCognicaDPCNL": "NORMALLY recommend conservative treatment.\nIF fever > 39°C THEN ALWAYS recommend antibiotics.\nIF patient age > 65 THEN MAYBE recommend hospitalization.\nIF chronic disease exists THEN recommend specialist consultation.\nONLY IF allergy history is clear THEN MAYBE recommend stronger medication.",
  "query": "recommend antibiotics",
  "complementaryOptions": [
    "recommend conservative treatment",
    "recommend antibiotics",
    "recommend hospitalization"
  ],
  "facts": [
    {"fact": "fever > 39°C", "factHold": true},
    {"fact": "patient age > 65", "factHold": false},
    {"fact": "chronic disease exists", "factHold": false},
    {"fact": "allergy history is clear", "factHold": true}
  ]
}
```

### Expected Response
```json
{
  "hasError": false,
  "cognicaPrediction": "Yes",
  "cognicaSummaryExplanation": "The given fact(s), \"Fever > 39°C\" supports the conclusion, \"Recommend antibiotics\"."
}
```

---

## Example 4: Project Resource Allocation

### Scenario
Determining how to allocate resources to a software project based on scope, timeline, and team availability.

### API Request
```json
{
  "actionType": "getPrediction",
  "policyInCognicaDPCNL": "NORMALLY allocate 2 developers.\nIF project scope is large THEN ALWAYS allocate 5 developers.\nIF deadline is urgent THEN MAYBE allocate extra resources.\nIF client is high-value THEN allocate senior developers.\nONLY IF budget is limited THEN MAYBE use junior developers.",
  "query": "allocate 5 developers",
  "complementaryOptions": [
    "allocate 2 developers",
    "allocate 3 developers",
    "allocate 5 developers"
  ],
  "facts": [
    {"fact": "project scope is large", "factHold": true},
    {"fact": "deadline is urgent", "factHold": true},
    {"fact": "client is high-value", "factHold": false},
    {"fact": "budget is limited", "factHold": false}
  ]
}
```

### Expected Response
```json
{
  "hasError": false,
  "cognicaPrediction": "Yes",
  "cognicaSummaryExplanation": "The given fact(s), \"Project scope is large\" supports the conclusion, \"Allocate 5 developers\"."
}
```

---

## JavaScript Test Code

### Test Function
```javascript
async function testCognicaAPI() {
  const testCases = [
    {
      name: "Seller Assistant - Regular Customer",
      request: {
        actionType: 'getPrediction',
        policyInCognicaDPCNL: 'NORMALLY sell the product at its high price.',
        query: 'sell the product at the lower price',
        complementaryOptions: ['high price', 'low price'],
        facts: [
          { fact: 'buyer is regular', factHold: true }
        ]
      }
    },
    // Add more test cases...
  ];

  for (const test of testCases) {
    console.log(`Running: ${test.name}`);
    try {
      const response = await window.cognicaAPI.getPrediction(test.request);
      console.log('Result:', response);
      console.log('---');
    } catch (error) {
      console.error('Test failed:', error);
    }
  }
}

// Run in console: testCognicaAPI()
```

---

## Policy Syntax Guidelines

### Valid Modifiers

| Modifier | Behavior | Example |
|----------|----------|---------|
| NORMALLY | Default case | `NORMALLY apply standard rules` |
| IF...THEN | Standard condition | `IF condition THEN action` |
| ONLY IF...THEN | Restrictive condition | `ONLY IF condition THEN action` |
| ALWAYS | Mandatory rule | `IF condition THEN ALWAYS action` |
| NEVER | Prohibition | `IF condition THEN NEVER action` |
| MAYBE | Optional rule | `IF condition THEN MAYBE action` |

### Policy Writing Tips

1. **Be Specific**: Use clear, unambiguous statements
   - ✅ "IF credit score is below 600 THEN reject the loan"
   - ❌ "IF credit is bad THEN no loan"

2. **Match Query**: Ensure query matches policy conclusions
   - ✅ Policy: "sell at low price" | Query: "sell at low price"
   - ❌ Policy: "sell at low price" | Query: "don't sell"

3. **Complete Facts**: Provide all facts referenced in policy
   - ✅ Provide: "credit score is below 600"
   - ❌ Leave out facts required by policy

4. **Logical Consistency**: Ensure no conflicting rules
   - ✅ "IF A THEN Y" and "IF B THEN Y"
   - ❌ "IF A THEN X" and "IF A THEN ALWAYS Z"

5. **Clear Options**: Options should be mutually exclusive or well-defined
   - ✅ ["approve loan", "reject loan"]
   - ❌ ["approve", "maybe approve", "reject"]

---

## Error Response Examples

### Example Error: Invalid Credentials
```json
{
  "hasError": true,
  "errorMessage": "Failed to connect to Cognica API: 401 Unauthorized"
}
```

### Example Error: Empty Policy
```json
{
  "hasError": true,
  "errorMessage": "An error occurred: null"
}
```

### Example Error: Network Error
```json
{
  "hasError": true,
  "errorMessage": "Failed to connect to Cognica API: Connection refused"
}
```

---

## Testing Checklist

- [ ] Backend runs on port 8080
- [ ] Cognica API credentials updated in CognicaController
- [ ] Frontend can reach backend at http://localhost:8080
- [ ] Test /api/predict endpoint with sample request
- [ ] All examples above complete successfully
- [ ] Custom policies can be submitted
- [ ] Error cases are handled gracefully
- [ ] Explanations make sense for your domain
