within TRANSFORM.Mechanics.Rotational.Sources;
model VariableSpeed "Speed source model, independent of the torque"
  extends Modelica.Mechanics.Rotational.Interfaces.PartialTorque;
  import TRANSFORM.Units.Conversions.Functions.AngularVelocity_rad_s.from_rpm;

  parameter Boolean use_port=false "= true to take the speed from w_ext, false from w_fixed"
    annotation (
    Evaluate=true,
    HideResult=true,
    choices(checkBox=true));
  parameter Modelica.Units.SI.AngularVelocity w_fixed=from_rpm(1500)
    "Fixed speed" annotation (Dialog(enable=not use_port));

  Modelica.Blocks.Interfaces.RealInput w_ext(unit="rad/s") if use_port "Speed input"
    annotation (Placement(transformation(extent={{-140,-20},{-100,20}}),
        iconTransformation(extent={{-140,-20},{-100,20}})));

protected
  Modelica.Blocks.Interfaces.RealInput w(unit="rad/s")
    "Angular velocity of flange with respect to support (= der(phi))";
equation
  connect(w, w_ext);
  if not use_port then
    w = w_fixed;
  end if;

  w = der(phi);

  annotation (Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},
            {100,100}}), graphics={Line(points={{0,-100},{0,100}}, color={0,0,127}),
          Text(extent={{-116.0,-40.0},{128.0,-16.0}}, textString="%w_fixed")}),
      Documentation(info="<html>
<p>Turns the flange at a set speed, whatever torque that takes. For a motor whose speed depends on the load, use <a href=\"modelica://TRANSFORM.Mechanics.SimpleMotor\">SimpleMotor</a>.</p>
</html>"));
end VariableSpeed;
