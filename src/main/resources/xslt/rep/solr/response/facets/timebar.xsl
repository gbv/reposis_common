<?xml version="1.0" encoding="UTF-8"?>
<xsl:stylesheet version="3.0"
  xmlns:mcri18n="http://www.mycore.de/xslt/i18n"
  xmlns:xsl="http://www.w3.org/1999/XSL/Transform"
  exclude-result-prefixes="#all">

  <xsl:template match="facet[@name='mods.yearIssued']" mode="custom-facet">
    <xsl:variable name="card-id" select="concat('rep-facet-timebar-', generate-id())" />
    <div id="{$card-id}" class="card mods.yearIssued rep-facet-timebar" hidden="hidden">
      <div class="card-header" data-mcr-toggle="collapse-next">
        <h3 class="card-title">
          <xsl:value-of select="mcri18n:translate('rep.facet.dateIssued')" />
        </h3>
      </div>
      <div class="card-body collapse show">
        <script src="{$WebApplicationBaseURL}js/timebar.js" type="text/javascript"></script>
        <div data-timebar="true"
          data-timebar-height="100"
          data-search-field="mods.yearIssued"
          data-timebar-facet="field"
          data-timebar-mincount="1"
          data-timebar-show-on-ready="#{$card-id}">
        </div>
      </div>
    </div>
  </xsl:template>

</xsl:stylesheet>
