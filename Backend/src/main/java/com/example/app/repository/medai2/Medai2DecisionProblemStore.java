package com.example.app.repository.medai2;

import java.io.IOException;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.stereotype.Component;

import com.example.app.repository.AbstractDecisionProblemStore;
import com.fasterxml.jackson.databind.ObjectMapper;

/**
 * Decision problem store for the duplicate Medical Query Assistant (medai2.html).
 * Unlike the clinical store, this one is NOT synced from the main builder database:
 * its baseline DPS is whatever is in data/medai2-decision-problems.json.
 */
@Component
public class Medai2DecisionProblemStore extends AbstractDecisionProblemStore {

    public Medai2DecisionProblemStore(
            @Value("classpath:data/medai2-decision-problems.json") Resource resource,
            ObjectMapper objectMapper) throws IOException {
        super(resource, objectMapper);
    }
}
