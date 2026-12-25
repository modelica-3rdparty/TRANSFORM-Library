within TRANSFORM.Math;
function indexFilter "Return array of indices from source contained or not contained in target"
  input Integer[:] source;
  input Integer[:] target;
  input Boolean contained = true;
  output Integer[if contained then size(target,1) else size(source,1)-size(target,1)] result;
protected
  Integer nS = size(source,1);
  Integer nT = size(target,1);
  Integer j = 0;
  Integer val;
algorithm
  assert(nS>nT,"source array must be larger than target array");
  for i in 1:nS loop
    val := Modelica.Math.Vectors.find(source[i], target);
    if contained then
      if val > 0 then
        j := j + 1;
        result[j] :=source[i];
      end if;
    else
      if val == 0 then
        j := j + 1;
        result[j] :=source[i];
      end if;
    end if;
  end for;
  annotation (Documentation(info="<html>
<p>Elements of <code>source</code> that are in <code>target</code>, or with <code>contained = false</code> those that are not, in the order of <code>source</code>.</p>
<p>For <code>source = {1,2,4,8,3}</code> and <code>target = {3,1,8}</code> the result is <code>{1,8,3}</code>, and <code>{2,4}</code> with <code>contained = false</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Every element of <code>target</code> must be in <code>source</code>, and none may be there twice: the length of the result follows from the lengths of the two lists alone.</li>
<li><code>source</code> must be longer than <code>target</code>.</li>
</ul>
</html>"));
end indexFilter;
