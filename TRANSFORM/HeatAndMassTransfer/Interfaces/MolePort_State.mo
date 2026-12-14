within TRANSFORM.HeatAndMassTransfer.Interfaces;
connector MolePort_State
  "Generic connector for defined state/non-flow variable (e.g., concentration - C)"
  extends MolePort;
  annotation(defaultComponentName = "port_b",
    Documentation(info="<html>
<p>Place it in a component that sets <code>C</code> at the port; <code>MolePort_Flow</code> is for one that sets <code>n_flow</code>. The two have the same variables and differ only in the icon, which is a guide for the user of the component and not a check; <code>UsersGuide.Connectors</code> shows how to connect them. <code>MolePort_Flow</code> describes the order of the substances and connections across an interface.</p>
</html>"), Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
            {100,100}}), graphics={Rectangle(
          extent={{-40,40},{40,-40}},
          lineColor={0,140,72},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid), Text(extent={{-150,110},{150,50}},
            textString="%name")}),
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{
            100,100}}), graphics={Rectangle(
          extent={{40,80},{80,40}},
          lineColor={0,140,72},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
                                  Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={0,140,72},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid)}));
end MolePort_State;
