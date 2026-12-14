within TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D;
partial model PartialFluidConduction "Base fluid conduction model"
  replaceable package Medium = Modelica.Media.Water.StandardWater
    constrainedby Modelica.Media.Interfaces.PartialMedium "Medium properties"
    annotation (choicesAllMatching=true, Dialog(tab="Internal Interface"));
  parameter Integer nV(min=1) = 1 "Number of discrete volumes"
    annotation(Dialog(tab="Internal Interface"));
  input Medium.ThermodynamicState[nV] states "Volume thermodynamic state"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Area crossAreas[nV] "Volumes cross sectional area"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Length dlengths[nV]
    "Volumes length"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Length dheights[nV] "Height(port_b) - Height(port_a) of each volume"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.MassFlowRate m_flows[nV - 1]
    "Mass flow rates from volume i to i+1, per pipe"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  input SI.Acceleration g_n "Gravitational acceleration"
    annotation (Dialog(tab="Internal Interface", group="Inputs"));
  // Variables defined by model
  output SI.HeatFlowRate Q_flows[nV - 1]
    "Heat flow rates from volume i to i+1, per pipe" annotation (
      Dialog(
      group="Outputs",
      tab="Internal Interface",
      enable=false));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
          Bitmap(extent={{-120,-100},{120,100}}, fileName="modelica://TRANSFORM/Resources/Images/Icons/ClosureModel_Qgen.jpg")}),
                                                                 Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the formulas for the heat flow in the fluid from one volume of a pipe to the next, the choices for <code>FluidConduction</code> of <a href=\"modelica://TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface\">GenericPipe_MultiTransferSurface</a>. A formula gives <code>Q_flows[i]</code>, the heat flow rate from volume <code>i</code> to volume <code>i+1</code>, positive in that direction. The pipe adds <code>Q_flows[i-1] - Q_flows[i]</code> to the energy balance of volume <code>i</code>. No heat passes through the ports of the pipe this way.</p>
<p>For a formula of your own, extend this model and use the inputs it needs: the states, cross-sectional areas, lengths and heights of the volumes, the mass flow rates <code>m_flows[i]</code> from volume <code>i</code> to <code>i+1</code> and the gravity. The flows <code>m_flows</code> and <code>Q_flows</code> are those of one pipe, whatever the pipe's <code>nParallel</code>. For example, with a given conductance <code>G</code>:</p>
<pre>
model MyFormula
  extends TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.PartialFluidConduction;
  parameter Modelica.Units.SI.ThermalConductance G;
equation
  for i in 1:nV - 1 loop
    Q_flows[i] = G*(Medium.temperature(states[i]) - Medium.temperature(states[i + 1]));
  end for;
end MyFormula;
</pre>
</html>"));
end PartialFluidConduction;
