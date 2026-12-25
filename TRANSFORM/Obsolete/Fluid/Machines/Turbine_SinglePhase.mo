within TRANSFORM.Obsolete.Fluid.Machines;
model Turbine_SinglePhase "Single-phase turbine model"
  extends TRANSFORM.Fluid.Machines.BaseClasses.PartialTurbine(eta_is=1.0,eta_mech=1.0);
extends TRANSFORM.Icons.ObsoleteModel;
Real p_ratio "port_b.p/port_a.p pressure ratio";

equation
  p_ratio = port_b.p/port_a.p;
  p_ratio = 1;

  annotation (obsolete="Obsolete model - removed in 1.5.0; use TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola",
  Documentation(info="<html>
<p>Obsolete: unfinished. It sets the outlet pressure equal to the inlet pressure, so it does no work. It is kept so that older models still work and will be removed in 1.5.0. Use <code>TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola</code>.</p>
</html>"), defaultComponentName="turbine",Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end Turbine_SinglePhase;
