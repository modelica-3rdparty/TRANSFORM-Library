within TRANSFORM.Fluid.ClosureRelations.PumpCharacteristics.Models.Power;
partial model PartialPowerChar
  "Base model for pump power characteristics"
  extends PartialCharacteristic;
  parameter SI.Power W_nominal "Nominal hydraulic power" annotation (Dialog(
        tab="Internal Interface", group="Nominal Operating Parameters"));
  parameter SI.Density d_nominal=Medium.density_phX(
      Medium.p_default,
      Medium.h_default,
      Medium.X_default) "Nominal density" annotation (Dialog(
        tab="Internal Interface", group="Nominal Operating Parameters"));
  input SI.MassFlowRate m_flow "Mass flow rate of one pump";
  SI.Power W "Shaft power of one pump";
equation
    affinityLaw = (N/N_nominal)^3*(diameter/diameter_nominal)^(n_D + 2);
  annotation (defaultComponentName="flowCurve",
  Icon(coordinateSystem(preserveAspectRatio=false), graphics={
                             Ellipse(
          extent={{100,100},{-100,-100}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid), Text(
          extent={{-64,12},{64,-14}},
          textColor={0,0,0},
          textString="%name")}),                     Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end PartialPowerChar;
