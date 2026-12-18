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

import org.jdom2.Element;
import org.junit.jupiter.api.Assertions;
import org.junit.jupiter.api.Test;
import org.mycore.common.MCRConstants;
import org.mycore.common.MCRTestConfiguration;
import org.mycore.common.MCRTestProperty;
import org.mycore.common.config.MCRConfigurationException;
import org.mycore.test.MyCoReTest;

@MyCoReTest
@MCRTestConfiguration(
    properties = {
        @MCRTestProperty(key = "MCR.MODS.EnrichmentResolver.DataSource.Test.IdentifierTypes", string = "doi isbn"),
        @MCRTestProperty(key = "MCR.MODS.EnrichmentResolver.DataSource.Test.doi.URI",
            string = "xslStyle:test2mods:https://example.org/doi/{0}"),
        @MCRTestProperty(key = "MCR.MODS.EnrichmentResolver.DataSource.Test.isbn.URI",
            string = "https://example.org/search?isbn={1}"),
        @MCRTestProperty(key = "MCR.MODS.EnrichmentResolver.DataSource.Test.urn.URI",
            string = "https://example.org/urn/{0}"),
        @MCRTestProperty(key = "MCR.MODS.EnrichmentResolver.IdentifierType.shelfmark",
            string = "mods:location/mods:shelfLocator")
    })
public class MCRResolverCommandsTest {

    @Test
    public void buildsDataSourceURIWithValue() {
        Assertions.assertEquals("xslStyle:test2mods:https://example.org/doi/10.1000/a b",
            MCRResolverCommands.buildDataSourceURI("Test", "doi", "10.1000/a b"));
    }

    @Test
    public void buildsDataSourceURIWithEncodedValue() {
        Assertions.assertEquals("https://example.org/search?isbn=978+3",
            MCRResolverCommands.buildDataSourceURI("Test", "isbn", "978 3"));
    }

    @Test
    public void failsForUnknownDataSource() {
        Assertions.assertThrows(MCRConfigurationException.class,
            () -> MCRResolverCommands.buildDataSourceURI("Unknown", "doi", "10.1000/a"));
    }

    @Test
    public void failsForUnsupportedIdentifierType() {
        MCRConfigurationException e = Assertions.assertThrows(MCRConfigurationException.class,
            () -> MCRResolverCommands.buildDataSourceURI("Test", "issn", "1234-5678"));
        Assertions.assertTrue(e.getMessage().contains("doi isbn"), e.getMessage());
    }

    @Test
    public void failsForUnlistedIdentifierTypeWithURI() {
        MCRConfigurationException e = Assertions.assertThrows(MCRConfigurationException.class,
            () -> MCRResolverCommands.buildDataSourceURI("Test", "urn", "urn:nbn:de:1"));
        Assertions.assertTrue(e.getMessage().contains("doi isbn"), e.getMessage());
    }

    @Test
    public void buildsPublicationWithDefaultIdentifierXPath() throws Exception {
        Element identifier = MCRResolverCommands.buildPublication("doi", "10.1000/a")
            .getChild("identifier", MCRConstants.MODS_NAMESPACE);
        Assertions.assertEquals("doi", identifier.getAttributeValue("type"));
        Assertions.assertEquals("10.1000/a", identifier.getText());
    }

    @Test
    public void buildsPublicationWithConfiguredIdentifierXPath() throws Exception {
        Element location = MCRResolverCommands.buildPublication("shelfmark", "A 123")
            .getChild("location", MCRConstants.MODS_NAMESPACE);
        Assertions.assertEquals("A 123", location.getChildText("shelfLocator", MCRConstants.MODS_NAMESPACE));
    }

    @Test
    public void reportsEmptyResult() {
        Assertions.assertTrue(MCRResolverCommands.findMODSProblem(null).isPresent());
    }

    @Test
    public void reportsNonMODSResult() {
        Assertions.assertTrue(MCRResolverCommands.findMODSProblem(new Element("error")).get().contains("error"));
    }

    @Test
    public void reportsMODSWithoutChildren() {
        Element mods = new Element("mods", MCRConstants.MODS_NAMESPACE);
        Assertions.assertTrue(MCRResolverCommands.findMODSProblem(mods).get().contains("no children"));
    }
}
