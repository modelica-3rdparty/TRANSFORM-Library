within TRANSFORM.Media.Interfaces.Fluids.TableBased;
function setState_pT "Returns state record as function of p and T"
  extends Modelica.Icons.Function;
  input AbsolutePressure p "Pressure";
  input Temperature T "Temperature";
  output ThermodynamicState state "Thermodynamic state";
algorithm
  state.T := T;
  state.p := p;
  annotation(smoothOrder=3,
    Documentation(info="<html>
<p>Thermodynamic state of a medium based on tables from pressure and temperature. The state holds just these two; every property follows from them. The range <code>T_min</code> to <code>T_max</code> is not checked here.</p>
</html>"));
end setState_pT;
