within TRANSFORM.Media.ExternalMedia.CoolProp;
package Helium "Helium | Two Phase | Cool Prop"
  extends ExternalMedia.Media.CoolPropMedium(
    mediumName = "Helium",
    substanceNames = {"helium|enable_SVDSBTL=1"},
    ThermoStates = Modelica.Media.Interfaces.Choices.IndependentVariables.ph,
    SpecificEnthalpy(start=2e5));
  annotation (Documentation(info="<html>
<p>Helium with liquid and vapor from the property program CoolProp. It needs the Modelica library ExternalMedia. The state variables are pressure and specific enthalpy.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Media/ExternalMedia/CoolProp/Helium.html\">Helium-xenon mixture and gases of CoolProp</a> (web page).</p>
</html>"));
end Helium;
