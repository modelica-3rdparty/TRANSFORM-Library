within TRANSFORM.Obsolete.Fluid.Machines.BaseClasses.TurbineCharacteristics;
package NondimensionalCurves
  extends TRANSFORM.Icons.ObsoleteModel;
  annotation (obsolete="Obsolete package - removed in 1.5.0; use TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola",
    Documentation(info="<html>
<p>Obsolete: no turbine model can use these curves. <code>Sine</code> holds two sine waves, not the data of a machine. The package is kept so that older models still work and will be removed in 1.5.0. Use <code>TRANSFORM.Fluid.Machines.Turbine_SinglePhase_Stodola</code>.</p>
</html>"));
end NondimensionalCurves;
