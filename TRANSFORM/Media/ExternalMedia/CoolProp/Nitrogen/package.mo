within TRANSFORM.Media.ExternalMedia.CoolProp;
package Nitrogen "Nitrogen | Two Phase | Cool Prop"
  extends ExternalMedia.Media.CoolPropMedium(
    mediumName = "Nitrogen",
    substanceNames = {"N2"},
    ThermoStates = Modelica.Media.Interfaces.Choices.IndependentVariables.ph,
    SpecificEnthalpy(start=2e5));
  annotation (Documentation(info="<html>
<p>Nitrogen with liquid and vapor from the property program CoolProp. It needs the Modelica library ExternalMedia. The state variables are pressure and specific enthalpy.</p>
</html>"));
end Nitrogen;
