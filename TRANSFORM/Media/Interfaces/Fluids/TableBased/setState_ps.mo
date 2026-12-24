within TRANSFORM.Media.Interfaces.Fluids.TableBased;
function setState_ps "Returns state record as function of p and s"
  extends Modelica.Icons.Function;
  input AbsolutePressure p "Pressure";
  input SpecificEntropy s "Specific entropy";
  output ThermodynamicState state "Thermodynamic state";
algorithm
  state :=ThermodynamicState(p=p,T=T_ps(p,s));
  annotation(Inline=true,smoothOrder=3,
    Documentation(info="<html>
<p>Thermodynamic state of a medium based on tables from pressure and specific entropy, with the temperature from <a href=\"modelica://TRANSFORM.Media.Interfaces.Fluids.TableBased.T_ps\">T_ps</a>.</p>
</html>"));
end setState_ps;
