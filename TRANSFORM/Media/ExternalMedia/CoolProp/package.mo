within TRANSFORM.Media.ExternalMedia;
package CoolProp
  annotation (Documentation(info="<html>
<p>Fluids with liquid and vapor from the property program CoolProp. They need the Modelica library ExternalMedia with CoolProp. The state variables are pressure and specific enthalpy.</p>
<p>They need ExternalMedia 4.1.2 or later. CoolProp finds a state faster with tables (option <code>enable_SVDSBTL</code>); the values come from its equations. It makes the tables at the first use of a fluid and keeps them in the folder <code>.CoolProp</code> of the user.</p>
<p>For carbon dioxide, <a href=\"modelica://TRANSFORM.Media.Fluids.CarbonDioxide.CarbonDioxide_ph\">CarbonDioxide_ph</a> needs no other library and is faster.</p>
</html>"));
end CoolProp;
