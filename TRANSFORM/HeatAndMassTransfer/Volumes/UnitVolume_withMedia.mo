within TRANSFORM.HeatAndMassTransfer.Volumes;
model UnitVolume_withMedia "Lumped solid volume model"
  import Modelica.Fluid.Types.Dynamics;
  extends TRANSFORM.Fluid.Interfaces.Records.Visualization_showName;
  parameter Real nParallel=1 "# of parallel components";
  replaceable package Material =
    TRANSFORM.Media.Interfaces.Solids.PartialAlloy
    "Material properties" annotation (choicesAllMatching=true);
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of energy balances"
    annotation (Dialog(tab="Initialization", group="Dynamics"));
  parameter SI.Temperature T_start = 298.15 "Start temperature"
    annotation(Dialog(tab = "Initialization",group="Start Value: Temperature"));
  // The mass must not depend on a start value: the density is that of Material.T_reference.
  parameter SI.Density d_reference=Material.density(Material.setState_T(Material.T_reference))
    "Density of the solid at the size V gives, which sets the mass m"
    annotation (Dialog(tab="Advanced"));
  input SI.Volume V "Volume of one parallel component" annotation(Dialog(group="Inputs"));
  input SI.HeatFlowRate Q_gen = 0 "Heat generation rate in one parallel component" annotation(Dialog(group="Inputs"));
  SI.InternalEnergy U "Internal energy";
  final parameter SI.Mass m(fixed=false) "Mass, that of V at the start";
  SI.Mass delta_m(min=-Modelica.Constants.inf) "Mass m minus mass of the current volume at the current density";
  Material.BaseProperties material(T(stateSelect=(if energyDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer),
        start=T_start)) "Material properties of the volume";
  Interfaces.HeatPort_State port "Heat port of the volume"
    annotation (Placement(transformation(extent={{-10,-110},{10,-90}})));
initial equation
  m = V*d_reference;
  if energyDynamics == Dynamics.SteadyStateInitial then
    der(U) = 0;
  elseif energyDynamics == Dynamics.FixedInitial then
    material.T = T_start;
  end if;
equation
  // Total Quantities
  delta_m = m - V*material.d;
  U = m*material.u;
  // Energy Balance
  if energyDynamics == Dynamics.SteadyState then
    0 =port.Q_flow/nParallel + Q_gen;
  else
    der(U) =port.Q_flow/nParallel + Q_gen;
  end if;
  // Port Definitions
  port.T = material.T;
  annotation (defaultComponentName="volume",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Polygon(
          points={{0,77},{-20,73},{-40,67},{-52,53},{-58,45},{-68,35},{-72,23},
            {-76,9},{-78,-5},{-76,-21},{-76,-33},{-76,-43},{-70,-55},{-64,-63},
            {-48,-67},{-30,-73},{-18,-73},{-2,-75},{8,-79},{22,-79},{32,-77},
            {42,-71},{54,-65},{56,-63},{66,-51},{68,-43},{70,-41},{72,-25},{
            76,-11},{78,-3},{78,13},{74,25},{66,35},{54,43},{44,51},{36,67},{
            26,75},{0,77}},
          lineColor={0,0,0},
          fillColor={192,192,192},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-58,45},{-68,35},{-72,23},{-76,9},{-78,-5},{-76,-21},{-76,
            -33},{-76,-43},{-70,-55},{-64,-63},{-48,-67},{-30,-73},{-18,-73},
            {-2,-75},{8,-79},{22,-79},{32,-77},{42,-71},{54,-65},{42,-67},{40,
            -67},{30,-69},{20,-71},{18,-71},{10,-71},{2,-67},{-12,-63},{-22,
            -63},{-30,-61},{-40,-55},{-50,-45},{-56,-33},{-58,-25},{-58,-15},
            {-60,-3},{-60,5},{-60,17},{-58,27},{-56,29},{-52,37},{-48,45},{
            -44,55},{-40,67},{-58,45}},
          lineColor={0,0,0},
          fillColor={160,160,164},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-149,112},{151,72}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true,showName))}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Solid volume with one temperature and one heat port, with the properties of a material package. As in <code>UnitVolume</code>, the port is at the temperature of the volume; <code>SimpleWall</code> includes the conduction resistance.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The mass is fixed: <code>V</code> at the start of the run times <code>d_reference</code>, by default the density at the reference temperature of <code>Material</code>. A density that changes with temperature, or a <code>V</code> that changes in time, neither adds nor removes material.</li>
</ul>
</html>"));
end UnitVolume_withMedia;
