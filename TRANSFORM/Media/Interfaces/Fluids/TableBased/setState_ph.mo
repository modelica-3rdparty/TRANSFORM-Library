within TRANSFORM.Media.Interfaces.Fluids.TableBased;
function setState_ph "Returns state record as function of p and h"
  extends Modelica.Icons.Function;
  input AbsolutePressure p "Pressure";
  input SpecificEnthalpy h "Specific enthalpy";
  output ThermodynamicState state "Thermodynamic state";
algorithm
  state :=ThermodynamicState(p=p,T=T_ph(p,h));
  annotation(Inline=true,smoothOrder=3,
    Documentation(info="<html>
<p>Thermodynamic state of a medium based on tables from pressure and specific enthalpy, with the temperature from <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.TableBased.T_ph\">T_ph</a>.</p>
</html>"));
end setState_ph;
