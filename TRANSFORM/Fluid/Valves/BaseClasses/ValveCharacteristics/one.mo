within TRANSFORM.Fluid.Valves.BaseClasses.ValveCharacteristics;
function one "Constant characteristic"
  extends baseFun;
algorithm
  rc := 1;
  annotation (Documentation(info="<html>
<p>The value 1 at any opening. It is meant for a factor that does not depend on the opening, such as the choices <code>FlCharacteristic</code> of <code>ValveVaporizing</code> and <code>xtCharacteristic</code> of <code>ValveCompressible</code>. As <code>valveCharacteristic</code> it gives a valve that never closes.</p>
</html>"));
end one;
