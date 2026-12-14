within TRANSFORM.HeatAndMassTransfer.Interfaces;
connector HeatPort_State
  "Generic connector for defined state/non-flow variable (e.g., temperature - T)"
  extends Modelica.Thermal.HeatTransfer.Interfaces.HeatPort;
  annotation(defaultComponentName = "port_b",
    Documentation(info="<html>
<p>Place it in a component that sets <code>T</code> at the port; <code>HeatPort_Flow</code> is for one that sets <code>Q_flow</code>. The two have the same variables and differ only in the icon, which is a guide for the user of the component and not a check; <code>UsersGuide.Connectors</code> shows how to connect them.</p>
</html>"), Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
            {100,100}}), graphics={Rectangle(
          extent={{-40,40},{40,-40}},
          lineColor={191,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid), Text(extent={{-150,110},{150,50}},
            textString="%name")}),
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{
            100,100}}), graphics={Rectangle(
          extent={{40,20},{80,-20}},
          lineColor={191,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
                                  Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={191,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid)}));
end HeatPort_State;
