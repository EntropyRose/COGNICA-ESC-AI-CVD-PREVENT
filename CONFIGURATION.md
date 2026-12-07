# Cognica API Configuration

## Step 1: Update Credentials

The Cognica API requires Basic Authentication. You need to update your credentials in the backend code.

### Option 1: Update in Code (Development)

Edit `Backend/src/main/java/com/example/app/controller/CognicaController.java`:

```java
headers.setBasicAuth("YOUR_USERNAME", "YOUR_PASSWORD");
```

Replace `YOUR_USERNAME` and `YOUR_PASSWORD` with your actual Cognica API credentials.

### Option 2: Use Environment Variables (Recommended for Production)

1. Update `CognicaController.java`:
```java
String username = System.getenv("COGNICA_USERNAME");
String password = System.getenv("COGNICA_PASSWORD");
headers.setBasicAuth(username, password);
```

2. Set environment variables:
   - **Windows**: Add to system environment variables
   - **Linux/Mac**: `export COGNICA_USERNAME=your_username`
   - **Docker**: Add to `.env` file or docker-compose

### Option 3: Use Spring Configuration (Best Practice)

1. Update `application.properties`:
```properties
cognica.api.url=https://cognica.cs.ucy.ac.cy/COGNICAd/api.php
cognica.api.username=${COGNICA_USERNAME}
cognica.api.password=${COGNICA_PASSWORD}
```

2. Update `CognicaController.java`:
```java
@RestController
@RequestMapping("/api")
public class CognicaController {

    @Value("${cognica.api.url}")
    private String cognicaUrl;
    
    @Value("${cognica.api.username}")
    private String cognicaUsername;
    
    @Value("${cognica.api.password}")
    private String cognicaPassword;

    @PostMapping("/predict")
    public ResponseEntity<CognicaResponse> getPrediction(@RequestBody CognicaRequest request) {
        // ... use cognicaUrl, cognicaUsername, cognicaPassword
    }
}
```

## Step 2: Frontend Configuration

### Update API URL (if needed)

If your backend is NOT running on `http://localhost:8080`, update `app.js`:

```javascript
const API_BASE_URL = 'http://your-backend-url:port/api';
```

## Step 3: CORS Configuration (if Frontend and Backend are on different domains)

If serving frontend from a different origin, add CORS support to your Spring Boot backend:

1. Create a new file `BackendConfig.java`:

```java
package com.example.app.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class CorsConfig implements WebMvcConfigurer {
    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/api/**")
                .allowedOrigins("*")  // Change "*" to specific domain in production
                .allowedMethods("GET", "POST", "PUT", "DELETE")
                .allowedHeaders("*")
                .allowCredentials(false)
                .maxAge(3600);
    }
}
```

## Step 4: Test the Integration

### Quick Test with Browser Console

1. Start the backend (Gradle wrapper is included):
   ```bash
   cd Backend
   ./gradlew bootRun    # on Windows: gradlew.bat bootRun
   ```
   > If you see `'.\gradlew' is not recognized`, the wrapper files haven't been generated.
   > Install Gradle globally and run `gradle wrapper` inside the Backend directory, or open the project in an IDE and let it create the wrapper.


2. Open DevTools in your browser (F12)

3. Test the API:
   ```javascript
   const request = {
       actionType: 'getPrediction',
       policyInCognicaDPCNL: 'NORMALLY action1.',
       query: 'action1 should happen',
       complementaryOptions: ['action1', 'action2'],
       facts: [{ fact: 'fact1', factHold: true }]
   };
   
   fetch('http://localhost:8080/api/predict', {
       method: 'POST',
       headers: {'Content-Type': 'application/json'},
       body: JSON.stringify(request)
   }).then(r => r.json()).then(console.log);
   ```

### Test with cURL (Command Line)

```bash
curl -X POST http://localhost:8080/api/predict \
  -H "Content-Type: application/json" \
  -d '{
    "actionType": "getPrediction",
    "policyInCognicaDPCNL": "NORMALLY sell high.",
    "query": "sell high",
    "complementaryOptions": ["sell high", "sell low"],
    "facts": [{"fact": "regular customer", "factHold": true}]
  }'
```

## Step 5: Troubleshooting

### Error: 503 Service Unavailable
- Check that Cognica API credentials are correct
- Verify Cognica API is accessible: `https://cognica.cs.ucy.ac.cy/COGNICAd/api.php`
- Check network connectivity

### Error: 401 Unauthorized
- Credentials are incorrect
- Username or password missing or malformed

### Error: CORS Issues
- Add CORS configuration (see Step 3)
- Check frontend is connecting to correct backend URL

### Error: Empty Policy/Query
- Validate that policy and query are not empty before submitting
- Check policy syntax follows Cognica DP CNL format

## Security Considerations

1. **Never hardcode credentials** in source code for production
2. **Use environment variables** for sensitive data
3. **Enable HTTPS** in production
4. **Restrict CORS** to specific domains
5. **Validate input** on both frontend and backend
6. **Use HTTPS only** for Cognica API calls
7. **Implement rate limiting** if exposed publicly
8. **Log API errors** for monitoring

## Files Modified/Created

- ✅ `Backend/src/main/java/com/example/app/controller/CognicaController.java` - Updated
- ✅ `Backend/src/main/java/com/example/app/model/CognicaRequest.java` - Created
- ✅ `Backend/src/main/java/com/example/app/model/CognicaResponse.java` - Created
- ✅ `Backend/src/main/java/com/example/app/model/Fact.java` - Created
- ✅ `Backend/build.gradle` and `Backend/settings.gradle` - Added for Gradle build (remove `pom.xml` if you won’t use Maven)
- ✅ `Frontend/app.js` - Updated with Cognica integration
- ✅ `Frontend/DecisionProblems.html` - Updated with example UI
- ✅ `Frontend/style.css` - Enhanced styling
