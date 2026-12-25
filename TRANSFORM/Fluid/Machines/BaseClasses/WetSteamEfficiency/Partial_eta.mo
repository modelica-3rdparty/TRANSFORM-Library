within TRANSFORM.Fluid.Machines.BaseClasses.WetSteamEfficiency;
partial model Partial_eta "Base model for steam turbine efficiency"
 input SItf.NonDim x_abs_in "Inlet steam quality";
 input SItf.NonDim x_abs_out "Outlet steam quality";
  parameter SI.Efficiency eta_nominal = 0.85 "Isentropic efficiency with dry steam";
  SI.Efficiency eta "Isentropic efficiency";
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the efficiency models of <code>SteamTurbine</code>: the isentropic efficiency <code>eta</code> from the steam quality at inlet and outlet. The turbine gives both qualities as mass fractions of steam between 0 and 1.</p>
<h4>Use</h4>
<ul>
<li>An extending model adds one equation, for <code>eta</code>.</li>
</ul>
</html>"));
end Partial_eta;
