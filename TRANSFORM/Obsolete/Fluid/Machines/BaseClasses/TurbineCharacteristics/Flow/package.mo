within TRANSFORM.Obsolete.Fluid.Machines.BaseClasses.TurbineCharacteristics;
package Flow
  extends TRANSFORM.Icons.ObsoleteModel;
  annotation (obsolete="Obsolete package - removed in 1.5.0; use TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola",
    Documentation(info="<html>
<p>Obsolete: the flow characteristics of the obsolete <code>Turbine_SinglePhase_Mechanical</code>. The corrected flow is divided by both pressures instead of their ratio. The package is kept so that older models still work and will be removed in 1.5.0. Use <code>TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola</code>.</p>
</html>"));
end Flow;
