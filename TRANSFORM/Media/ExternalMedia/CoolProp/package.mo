within TRANSFORM.Media.ExternalMedia;
package CoolProp
  annotation (Documentation(info="<html>
<p>Fluids with liquid and vapor from the property program CoolProp. They need the Modelica library ExternalMedia with CoolProp. The state variables are pressure and specific enthalpy.</p>
<p>They need ExternalMedia 4.1.2 or later. CoolProp finds a state faster with tables (option <code>enable_SVDSBTL</code>); the values come from its equations. It makes the tables at the first use of a fluid and keeps them in the folder <code>.CoolProp</code> of the user.</p>
<p>The packages <a href=\"modelica://TRANSFORM.Media.Fluids.CarbonDioxide\">CarbonDioxide</a>, <a href=\"modelica://TRANSFORM.Media.Fluids.Helium\">Helium</a>, <a href=\"modelica://TRANSFORM.Media.Fluids.Nitrogen\">Nitrogen</a>, <a href=\"modelica://TRANSFORM.Media.Fluids.Hydrogen\">Hydrogen</a> and <a href=\"modelica://TRANSFORM.Media.Fluids.ParaHydrogen\">ParaHydrogen</a> in Media.Fluids have the same fluids up to 400 bar without another library.</p>
</html>"));
end CoolProp;
