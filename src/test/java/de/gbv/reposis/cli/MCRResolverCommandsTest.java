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

import java.util.Map;

import org.jdom2.Element;
import org.junit.Assert;
import org.junit.Test;
import org.mycore.common.MCRConstants;
import org.mycore.common.MCRTestCase;
import org.mycore.common.config.MCRConfigurationException;

public class MCRResolverCommandsTest extends MCRTestCase {

    @Override
    protected Map<String, String> getTestProperties() {
        Map<String, String> testProperties = super.getTestProperties();
        testProperties.put("MCR.MODS.EnrichmentResolver.DataSource.Test.IdentifierTypes", "doi isbn");
        testProperties.put("MCR.MODS.EnrichmentResolver.DataSource.Test.doi.URI",
            "xslStyle:test2mods:https://example.org/doi/{0}");
        testProperties.put("MCR.MODS.EnrichmentResolver.DataSource.Test.isbn.URI",
            "https://example.org/search?isbn={1}");
        testProperties.put("MCR.MODS.EnrichmentResolver.DataSource.Test.urn.URI", "https://example.org/urn/{0}");
        testProperties.put("MCR.MODS.EnrichmentResolver.IdentifierType.shelfmark",
            "mods:location/mods:shelfLocator");
        return testProperties;
    }

    @Test
    public void buildsDataSourceURIWithValue() {
        Assert.assertEquals("xslStyle:test2mods:https://example.org/doi/10.1000/a b",
            MCRResolverCommands.buildDataSourceURI("Test", "doi", "10.1000/a b"));
    }

    @Test
    public void buildsDataSourceURIWithEncodedValue() {
        Assert.assertEquals("https://example.org/search?isbn=978+3",
            MCRResolverCommands.buildDataSourceURI("Test", "isbn", "978 3"));
    }

    @Test(expected = MCRConfigurationException.class)
    public void failsForUnknownDataSource() {
        MCRResolverCommands.buildDataSourceURI("Unknown", "doi", "10.1000/a");
    }

    @Test
    public void failsForUnsupportedIdentifierType() {
        try {
            MCRResolverCommands.buildDataSourceURI("Test", "issn", "1234-5678");
            Assert.fail("expected a configuration exception");
        } catch (MCRConfigurationException e) {
            Assert.assertTrue(e.getMessage(), e.getMessage().contains("doi isbn"));
        }
    }

    @Test
    public void failsForUnlistedIdentifierTypeWithURI() {
        try {
            MCRResolverCommands.buildDataSourceURI("Test", "urn", "urn:nbn:de:1");
            Assert.fail("expected a configuration exception");
        } catch (MCRConfigurationException e) {
            Assert.assertTrue(e.getMessage(), e.getMessage().contains("doi isbn"));
        }
    }

    @Test
    public void buildsPublicationWithDefaultIdentifierXPath() throws Exception {
        Element identifier = MCRResolverCommands.buildPublication("doi", "10.1000/a")
            .getChild("identifier", MCRConstants.MODS_NAMESPACE);
        Assert.assertEquals("doi", identifier.getAttributeValue("type"));
        Assert.assertEquals("10.1000/a", identifier.getText());
    }

    @Test
    public void buildsPublicationWithConfiguredIdentifierXPath() throws Exception {
        Element location = MCRResolverCommands.buildPublication("shelfmark", "A 123")
            .getChild("location", MCRConstants.MODS_NAMESPACE);
        Assert.assertEquals("A 123", location.getChildText("shelfLocator", MCRConstants.MODS_NAMESPACE));
    }

    @Test
    public void reportsEmptyResult() {
        Assert.assertTrue(MCRResolverCommands.findMODSProblem(null).isPresent());
    }

    @Test
    public void reportsNonMODSResult() {
        Assert.assertTrue(MCRResolverCommands.findMODSProblem(new Element("error")).get().contains("error"));
    }

    @Test
    public void reportsMODSWithoutChildren() {
        Element mods = new Element("mods", MCRConstants.MODS_NAMESPACE);
        Assert.assertTrue(MCRResolverCommands.findMODSProblem(mods).get().contains("no children"));
    }
}
