package com.example.app.controller;

import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.example.app.model.Fact;
import com.example.app.model.StoredCognicaRequest;
import com.example.app.service.Medai2StoredRequestService;
import com.example.app.util.RuleTransformer;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;

/**
 * API for the duplicate Medical Query Assistant (medai2.html).
 * Same shape as {@link ClinicalController}, but its DPS baseline is
 * data/medai2-decision-problems.json instead of a copy of the main builder DB.
 */
@RestController
@RequestMapping("/api/medai2")
@CrossOrigin(origins = "*")
public class Medai2Controller {

    @Autowired
    private Medai2StoredRequestService service;

    @Autowired
    private ObjectMapper objectMapper;

    /** Returns every DP with fact values reset to unknown, so the patient form fills them in. */
    @GetMapping("/stored-requests")
    public ResponseEntity<List<StoredCognicaRequest>> getAllStoredRequests() {
        List<StoredCognicaRequest> out = new ArrayList<>();
        for (StoredCognicaRequest r : service.getAllRequests()) {
            out.add(withUnknownFacts(r));
        }
        return ResponseEntity.ok(out);
    }

    @GetMapping("/stored-requests/{id}")
    public ResponseEntity<StoredCognicaRequest> getStoredRequest(@PathVariable Long id) {
        Optional<StoredCognicaRequest> request = service.getRequestById(id);
        return request.map(r -> ResponseEntity.ok(withUnknownFacts(r)))
                      .orElseGet(() -> ResponseEntity.notFound().build());
    }

    @GetMapping("/stored-requests/search")
    public ResponseEntity<List<StoredCognicaRequest>> searchStoredRequests(@RequestParam String query) {
        return ResponseEntity.ok(service.searchByName(query));
    }

    @PostMapping("/stored-requests/save")
    public ResponseEntity<StoredCognicaRequest> saveStoredRequest(@RequestBody StoredCognicaRequest request) {
        try {
            String originalPolicy = request.getPolicyInCognicaDPCNL();
            if (originalPolicy == null || originalPolicy.isBlank()
                    || originalPolicy.toUpperCase().contains("ELSE")) {
                return ResponseEntity.badRequest().build();
            }
            request.setOriginalPolicyInCognicaDPCNL(originalPolicy);
            request.setPolicyInCognicaDPCNL(RuleTransformer.transformPolicyText(originalPolicy));
            if (request.getFactsJson() == null || request.getFactsJson().isBlank()) {
                request.setFactsJson("[]");
            }
            return ResponseEntity.ok(service.saveRequest(request));
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @PutMapping("/stored-requests/{id}")
    public ResponseEntity<StoredCognicaRequest> updateStoredRequest(
            @PathVariable Long id,
            @RequestBody StoredCognicaRequest updatedRequest) {
        Optional<StoredCognicaRequest> existing = service.getRequestById(id);
        if (existing.isEmpty()) {
            return ResponseEntity.notFound().build();
        }
        try {
            String originalPolicy = updatedRequest.getPolicyInCognicaDPCNL();
            if (originalPolicy == null || originalPolicy.isBlank()
                    || originalPolicy.toUpperCase().contains("ELSE")) {
                return ResponseEntity.badRequest().build();
            }
            StoredCognicaRequest request = existing.get();
            request.setName(updatedRequest.getName());
            request.setNaturalLanguage(updatedRequest.getNaturalLanguage());
            request.setOriginalPolicyInCognicaDPCNL(originalPolicy);
            request.setPolicyInCognicaDPCNL(RuleTransformer.transformPolicyText(originalPolicy));
            request.setQuery(updatedRequest.getQuery() == null ? "" : updatedRequest.getQuery().trim());
            request.setComplementaryOptionsJson(
                updatedRequest.getComplementaryOptionsJson() == null ? "[]" : updatedRequest.getComplementaryOptionsJson()
            );
            if (updatedRequest.getFactsJson() != null && !updatedRequest.getFactsJson().isBlank()) {
                request.setFactsJson(updatedRequest.getFactsJson());
            }
            return ResponseEntity.ok(service.saveRequest(request));
        } catch (Exception e) {
            return ResponseEntity.badRequest().build();
        }
    }

    @DeleteMapping("/stored-requests/{id}")
    public ResponseEntity<Void> deleteStoredRequest(@PathVariable Long id) {
        service.deleteRequest(id);
        return ResponseEntity.ok().build();
    }

    private StoredCognicaRequest withUnknownFacts(StoredCognicaRequest source) {
        StoredCognicaRequest copy = new StoredCognicaRequest();
        copy.setId(source.getId());
        copy.setName(source.getName());
        copy.setNaturalLanguage(source.getNaturalLanguage());
        copy.setActionType(source.getActionType() != null ? source.getActionType() : "getPrediction");
        copy.setOriginalPolicyInCognicaDPCNL(source.getOriginalPolicyInCognicaDPCNL() != null
            ? source.getOriginalPolicyInCognicaDPCNL() : source.getPolicyInCognicaDPCNL());
        copy.setPolicyInCognicaDPCNL(source.getPolicyInCognicaDPCNL());
        copy.setQuery(source.getQuery() != null ? source.getQuery() : "");
        copy.setComplementaryOptionsJson(source.getComplementaryOptionsJson() != null
            ? source.getComplementaryOptionsJson() : "[]");
        copy.setVersion(source.getVersion());
        copy.setFactsJson(resetFactsToUnknown(source.getFactsJson()));
        copy.setLastResponseJson(null);
        return copy;
    }

    private String resetFactsToUnknown(String factsJson) {
        if (factsJson == null || factsJson.isBlank() || factsJson.trim().equals("[]")) {
            return "[]";
        }
        try {
            List<Fact> facts = objectMapper.readValue(factsJson, new TypeReference<List<Fact>>() {});
            List<Fact> reset = new ArrayList<>();
            for (Fact f : facts) {
                Fact copy = new Fact(f.getFact(), false, "unknown", f.getFactType());
                if (f.hasInternalSource()) {
                    copy.setInternalSourceDp(f.getInternalSourceDp());
                }
                if (f.hasRpSource()) {
                    copy.setRpSource(f.getRpSource());
                }
                reset.add(copy);
            }
            return objectMapper.writeValueAsString(reset);
        } catch (Exception e) {
            return "[]";
        }
    }
}
