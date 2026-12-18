/*
 * This file is part of ***  M y C o R e  ***
 * See https://www.mycore.de/ for details.
 *
 * MyCoRe is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * MyCoRe is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with MyCoRe.  If not, see <https://www.gnu.org/licenses/>.
 */

package de.gbv.reposis.cli;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.text.MessageFormat;
import java.util.Arrays;
import java.util.Locale;
import java.util.Optional;

import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;
import org.jdom2.Document;
import org.jdom2.Element;
import org.jdom2.output.Format;
import org.jdom2.output.XMLOutputter;
import org.mycore.common.MCRConstants;
import org.mycore.common.config.MCRConfiguration2;
import org.mycore.common.config.MCRConfigurationException;
import org.mycore.common.xml.MCRNodeBuilder;
import org.mycore.common.xml.MCRXMLHelper;
import org.mycore.common.xsl.uriresolver.MCRURIResolver;
import org.mycore.frontend.cli.annotation.MCRCommand;
import org.mycore.frontend.cli.annotation.MCRCommandGroup;
import org.mycore.mods.MCRMODSCommands;
import org.mycore.mods.enrichment.MCREnricher;
import org.mycore.mods.enrichment.MCRToXMLEnrichmentDebugger;

@MCRCommandGroup(name = "Reposis Resolver Commands")
public class MCRResolverCommands {

    private static final Logger LOGGER = LogManager.getLogger();

    private static final String ENRICHMENT_PREFIX = "MCR.MODS.EnrichmentResolver.";

    private static final String DEFAULT_IDENTIFIER_XPATH = "mods:identifier[@type=\"%s\"]";

    @MCRCommand(
        syntax = "show uri {0}",
        help = "Resolves the URI {0} and prints the resulting XML, like 'show uri mcrobject:mir_mods_00000001'.",
        order = 10)
    public static void showURI(String uri) {
        Element resolved = MCRURIResolver.obtainInstance().resolve(uri);
        LOGGER.info("Result of {}:\n{}", uri, toString(resolved));
    }

    @MCRCommand(
        syntax = "test enrichment data source {0} with {1} {2}",
        help = "Resolves the identifier {2} of type {1} with the enrichment data source {0} and prints the result"
            + " and whether the enricher would use it, like 'test enrichment data source DataCite with doi"
            + " 10.5281/zenodo.1234'.",
        order = 20)
    public static void testDataSource(String sourceID, String typeID, String value) {
        String uri;
        try {
            uri = buildDataSourceURI(sourceID, typeID, value);
        } catch (MCRConfigurationException e) {
            LOGGER.error(e.getMessage());
            return;
        }
        LOGGER.info("Data source {} resolves {} {} with {}", sourceID, typeID, value, uri);

        Element resolved;
        try {
            resolved = MCRURIResolver.obtainInstance().resolve(uri);
        } catch (Exception e) {
            LOGGER.error("Resolving {} failed, the enricher ignores this data source.", uri, e);
            return;
        }
        LOGGER.info("Result of {}:\n{}", uri, toString(resolved));

        Optional<String> problem = findMODSProblem(resolved);
        if (problem.isPresent()) {
            LOGGER.warn("The enricher ignores this result: {}", problem.get());
        } else {
            LOGGER.info("The result is valid MODS, the enricher uses it.");
        }
    }

    @MCRCommand(
        syntax = "test enrichment configuration {0} with {1} {2}",
        help = "Enriches a publication that only has the identifier {2} of type {1} with the enrichment"
            + " configuration {0} and prints every step and the result, like 'test enrichment configuration import"
            + " with doi 10.5281/zenodo.1234'.",
        order = 30)
    public static void testEnrichment(String configID, String typeID, String value) throws Exception {
        Element publication = buildPublication(typeID, value);

        MCREnricher enricher = new MCREnricher(configID);
        MCRToXMLEnrichmentDebugger debugger = new MCRToXMLEnrichmentDebugger();
        enricher.setDebugger(debugger);
        enricher.enrich(publication);

        LOGGER.info("Enrichment steps of {} {} with configuration {}:\n{}", typeID, value, configID,
            toString(debugger.getDebugXML()));
        LOGGER.info("Enriched publication:\n{}", toString(publication));
    }

    static String buildDataSourceURI(String sourceID, String typeID, String value) {
        String sourcePrefix = ENRICHMENT_PREFIX + "DataSource." + sourceID + ".";
        String types = MCRConfiguration2.getString(sourcePrefix + "IdentifierTypes")
            .orElseThrow(() -> new MCRConfigurationException("The enrichment data source " + sourceID
                + " is not configured, " + sourcePrefix + "IdentifierTypes is missing."));
        if (!Arrays.asList(types.split("\\s")).contains(typeID)) {
            throw new MCRConfigurationException("The enrichment data source " + sourceID
                + " does not support the identifier type " + typeID + ", only " + types + ".");
        }
        String pattern = MCRConfiguration2.getString(sourcePrefix + typeID + ".URI")
            .orElseThrow(() -> new MCRConfigurationException("The enrichment data source " + sourceID
                + " lists the identifier type " + typeID + ", but " + sourcePrefix + typeID + ".URI is missing."));
        Object[] params = { value, URLEncoder.encode(value, StandardCharsets.UTF_8) };
        return new MessageFormat(pattern, Locale.ROOT).format(params);
    }

    static Optional<String> findMODSProblem(Element resolved) {
        if (resolved == null) {
            return Optional.of("the result is empty.");
        }
        if (!"mods".equals(resolved.getName()) || !MCRConstants.MODS_NAMESPACE.equals(resolved.getNamespace())) {
            return Optional.of("the root element is " + resolved.getQualifiedName() + ", not mods:mods.");
        }
        if (resolved.getChildren().isEmpty()) {
            return Optional.of("the mods element has no children.");
        }
        try {
            MCRXMLHelper.validate(new Document(resolved.clone()), MCRMODSCommands.MODS_V3_XSD_URI);
        } catch (Exception e) {
            return Optional.of("the result is no valid MODS: " + e.getMessage());
        }
        return Optional.empty();
    }

    static Element buildPublication(String typeID, String value) throws Exception {
        String xPath = MCRConfiguration2.getString(ENRICHMENT_PREFIX + "IdentifierType." + typeID)
            .orElse(String.format(Locale.ROOT, DEFAULT_IDENTIFIER_XPATH, typeID));
        Element publication = new Element("mods", MCRConstants.MODS_NAMESPACE);
        new MCRNodeBuilder().buildElement(xPath, value, publication);
        return publication;
    }

    private static String toString(Element element) {
        return element == null ? "(empty)" : new XMLOutputter(Format.getPrettyFormat()).outputString(element);
    }
}
