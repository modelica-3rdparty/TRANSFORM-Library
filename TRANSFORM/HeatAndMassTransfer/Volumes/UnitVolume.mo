within TRANSFORM.HeatAndMassTransfer.Volumes;
model UnitVolume "Lumped solid volume model with properties as inputs"
  import Modelica.Fluid.Types.Dynamics;
  extends TRANSFORM.Fluid.Interfaces.Records.Visualization_showName;
  parameter Real nParallel=1 "# of parallel components";
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of energy balances"
    annotation (Dialog(tab="Initialization", group="Dynamics"));
  parameter SI.Temperature T_start = 298.15 "Start temperature"
    annotation(Dialog(tab = "Initialization",group="Start Value: Temperature"));
  parameter SI.Temperature T_reference = 273.15 "Reference temperature for zero internal energy" annotation(Dialog(tab="Advanced"));
  input SI.Volume V "Volume of one parallel component" annotation(Dialog(group="Inputs"));
  input SI.Density d "Density" annotation(Dialog(group="Inputs"));
  input SI.SpecificHeatCapacity cp "Specific heat capacity" annotation(Dialog(group="Inputs"));
  input SI.HeatFlowRate Q_gen = 0 "Heat generation rate in one parallel component" annotation(Dialog(group="Inputs"));
  SI.InternalEnergy U "m*cp*(T - T_reference): the internal energy if cp is constant, not if it depends on T";
  final parameter SI.Mass m(fixed=false) "Mass, that of d and V at the start";
  SI.Temperature T(stateSelect=(if energyDynamics == Dynamics.SteadyState then StateSelect.default else StateSelect.prefer),start=T_start) "Temperature";
  Interfaces.HeatPort_State port "Heat port of the volume"
    annotation (Placement(transformation(extent={{-10,-110},{10,-90}})));
initial equation
  m = d*V;
  if energyDynamics == Dynamics.SteadyStateInitial then
    der(T) = 0;
  elseif energyDynamics == Dynamics.FixedInitial then
    T = T_start;
  end if;
equation
  // Total Quantities
  U = m*cp*(T - T_reference);
  // Energy Balance
  if energyDynamics == Dynamics.SteadyState then
    0 =port.Q_flow/nParallel + Q_gen;
  else
    // Not der(U): where cp depends on T, U is not the stored energy.
    m*cp*der(T) =port.Q_flow/nParallel + Q_gen;
  end if;
  // Port Definitions
  port.T = T;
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
<p>Solid volume with one temperature and one heat port. The port is at the temperature of the volume, without the conduction resistance between its center and its surface; <code>SimpleWall_noMedia</code> includes that resistance, and <code>UnitVolume_withMedia</code> takes the properties from a material package.</p>
<h4>Use</h4>
<ul>
<li>The mass is fixed: <code>d*V</code> at the start of the run. Give <code>d</code> as the density at the size that <code>V</code> gives, not as an expression of the temperature. A <code>d</code> or <code>V</code> that changes during the run neither adds nor removes material.</li>
<li><code>cp</code> may be an expression of <code>T</code>: the heat capacity of the volume is <code>m*cp</code> at each moment. <code>U = m*cp*(T - T_reference)</code> is then not the stored energy, whose changes are the integral of the heat flow rate into the volume, <code>Q_gen</code> included.</li>
</ul>
</html>"));
end UnitVolume;
