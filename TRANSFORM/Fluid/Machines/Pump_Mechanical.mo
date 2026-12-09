within TRANSFORM.Fluid.Machines;
model Pump_Mechanical
  extends BaseClasses.PartialPump_nom;

  Modelica.Mechanics.Rotational.Interfaces.Flange_a shaft annotation (Placement(
        transformation(extent={{-10,50},{10,70}}, rotation=0),
        iconTransformation(extent={{-10,50},{10,70}})));

  SI.Power Q_mech "Mechanical power added to system (i.e., pumping power)";
  SI.Angle phi(start=0) "Shaft rotation angle";
  SI.Torque tau "Net torque acting on the pump";
  SI.AngularVelocity omega=N*2*Modelica.Constants.pi/60
    "Shaft angular velocity";

equation

  // Mechanical shaft power
  W = Q_mech;
  Q_mech = omega*tau;

  // Mechanical boundary conditions
  tau = shaft.tau;
  shaft.phi = phi;
  der(phi) = omega;

  annotation (
    defaultComponentName="pump",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>A <code>diameter</code> other than <code>diameter_nominal</code> follows <code>impellerScaling</code>: with <code>Similar</code> (default) it is a geometrically similar pump, flow ~ D<sup>3</sup>, head ~ D<sup>2</sup>, power ~ D<sup>5</sup>; with <code>Trimmed</code> it is the same pump with its impeller cut down, flow ~ D, head ~ D<sup>2</sup>, power ~ D<sup>3</sup> and the same efficiency. The trimming law is an approximation for small cuts; where the manufacturer gives a curve for the trimmed diameter, that curve is more accurate.</p>
<p>By default (<code>V = 0</code>) the pump holds no fluid. With an efficiency characteristic the enthalpy rise follows from the efficiency; it stays finite only where that efficiency is above 0, and the quadratic efficiency curves give 0 at zero flow by default. With <code>use_powerCharacteristic = true</code> it is regularized below <code>m_flow_small</code> (by default 1 % of <code>m_flow_nominal</code>), so that zero flow or zero speed does not stop a simulation; the outlet temperature there is not physical, and <code>W_lost</code> reports the power not given to the fluid; with <code>m_flow_small = 0</code>, or without <code>m_flow_nominal</code>, nothing is regularized and the pump cannot pass exactly zero flow without <code>V &gt; 0</code>. Set <code>V</code> to the pump's fluid volume when the flow can stop or reverse and that energy matters; the fluid then takes all the power and <code>W_lost</code> is 0.</p>
<p>With <code>use_powerCharacteristic = true</code> the efficiency <code>eta_is</code> is an output; it is reported as 0 where |<code>dh</code>| &le; <code>dh_small</code>.</p>
<p>Optional ports, all off by default: a heat port (<code>use_HeatPort</code>), a trace-substance port (<code>use_TraceMassPort</code>) and extra fluid ports at the fluid held in the pump (<code>use_FluidPorts</code>, which needs <code>V &gt; 0</code>). Without a volume the heat and trace substances go into the fluid leaving and are regularized below <code>m_flow_small</code>; <code>Q_lost</code> and <code>mC_lost</code> report what the flow does not carry. They are described in <code>BaseClasses.PartialPump_Simple</code>.</p>
<p>Quasidimensionless group (corrected, referred, or non-dimensional) definitions are summarised in Chart 4.2 of Source 1. Additional resource for corrected or referred speed: https://en.wikipedia.org/wiki/Corrected_speed.</p>
<p><br>Sources</p>
<p>1. P. P. WALSH and P. FLETCHER, <i>Gas Turbine Performance</i>, 2. ed., [repr.], Blackwell Science, Oxford (2004). </p>
</html>"));
end Pump_Mechanical;
