within TRANSFORM.Math;
function findPlace
  "Find the index next to which the target value fits in the array (requires monotonic array of positive values)"
  input Real e "Search for e";
  input Real v[:] "Real vector";
  output Integer result "result=0, if e < v[1], result=size(v,1) if e > v[end]";
protected
  Integer i=1;
  Integer j=-1;
algorithm

  if e < v[1] then
    j := 0;
  elseif e >= v[end] then
    j := size(v, 1);
  else
    while j == -1 and i <= size(v, 1) loop
      if e <= v[i] then
        j := i - 1;
      end if;
      i := i + 1;
    end while;
  end if;

  result := j;

  annotation (smoothOrder=1, Documentation(info="<html>
<p>Position of a value in a list that increases: the number of elements of <code>v</code> that lie below <code>e</code>. The value then lies between the elements <code>result</code> and <code>result + 1</code>.</p>
<p>For <code>v = {1,3,7,9,11}</code>:</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>e</th><th>result</th><th></th></tr>
<tr><td>0.5</td><td>0</td><td>below the list</td></tr>
<tr><td>5.5</td><td>2</td><td>between the second and the third element</td></tr>
<tr><td>12</td><td>5</td><td>above the list</td></tr>
</table>
<h4>Assumptions and limits</h4>
<ul>
<li>Do not rely on the result where <code>e</code> is equal to an element: at the last element it is the index of that element, at every other one it is one less.</li>
<li>The elements must increase; the function does not check it.</li>
</ul>
</html>"));
end findPlace;
