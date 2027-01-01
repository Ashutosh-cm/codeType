// Match quoted tokens first so their contents stay literal. Dollar tags delimit
// the PL/pgSQL bodies in the catalog, whose statements are SQL practice too.
const tokens=new RegExp(
  "'(?:''|[^'])*'|\"(?:\"\"|[^\"])*\"|\\$\\w*\\$|\\b(?:ALL|AND|ARRAY|AS|ASC|BEGIN|BETWEEN|BY|CASE|"
  + "CONTINUE|CREATE|CROSS|CURRENT|DECLARE|DEFAULT|DELETE|DESC|DISTINCT|DO|ELSE|ELSIF|END|EXCEPT|EXISTS|"
  + "FALSE|FETCH|FOR|FOREACH|FROM|FULL|FUNCTION|GROUP|HAVING|IF|IMMUTABLE|IN|INNER|INSERT|INTEGER|"
  + "INTERSECT|INTO|IS|JOIN|LANGUAGE|LEFT|LIKE|LIMIT|LOOP|NOT|NULL|OFFSET|ON|OR|ORDER|OUTER|OVER|"
  + "PARTITION|PLPGSQL|PRECEDING|RECURSIVE|REPLACE|RETURN|RETURNS|RIGHT|ROW|ROWS|SELECT|SET|STRICT|TABLE|"
  + "TEXT|THEN|TRUE|UNBOUNDED|UNION|UPDATE|VALUES|WHEN|WHERE|WHILE|WITH)\\b|\\b(?:ABS|ARRAY_APPEND|AVG|"
  + "CARDINALITY|COALESCE|COUNT|DENSE_RANK|GREATEST|LAG|LEAD|LEAST|LENGTH|LOWER|MAX|MIN|RANK|ROUND|"
  + "ROW_NUMBER|SUBSTR|SUBSTRING|SUM|TRIM|UPPER)(?=\\s*\\()",'gi')

export function sqlCaseMask(code:string){
  const mask=new Uint8Array(code.length)
  for(const match of code.matchAll(tokens)){
    if(/^[a-z]/i.test(match[0]))mask.fill(1,match.index!,match.index!+match[0].length)
  }
  return mask
}

export function matches(code:string,index:number,key:string,mask?:Uint8Array){
  return code[index]===key || (!!mask?.[index] && !!key && code[index].toLowerCase()===key.toLowerCase())
}
