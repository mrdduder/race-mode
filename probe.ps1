$e=$null;$t=$null
$ast=[System.Management.Automation.Language.Parser]::ParseFile("$PWD\RaceMode.ps1",[ref]$t,[ref]$e)
foreach($n in 'Get-TriplesSims','Test-StretchTicked','Test-StretchOn'){ $f=$ast.Find({param($a) $a -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $a.Name -eq $n},$true); Invoke-Expression $f.Extent.Text }
$script:Triples=@{Allow=$false;IrAllow=$false;Stretch=$true;Surround=$false}
$script:TriplesDraft=@{Surround=$false}
$script:TriplesFile='';$script:TriplesIrFile=''
foreach($vis in 'Visible','Collapsed'){
$script:Ui=@{TriplesPage=@{Visibility=$vis};TriplesAllow=@{IsChecked=$false};TriplesIrAllow=@{IsChecked=$false};TriplesStretch=@{IsChecked=$true}}
"$vis ticked=$(Test-StretchTicked) sims=[$(@(Get-TriplesSims) -join ' ')] count=$(@(Get-TriplesSims).Count)"
}
function A{ $a=$false;$b=$false;$c=$true; return @($(if($a){'1'}),$(if($b){'2'}),$(if($c){'3'}) | Where-Object { $_ }) }
function B{ $a=$false;$c=$true; return @($(if($a){'1'}),$(if($c){'3'}) | Where-Object { $_ }) }
"A=[$(@(A) -join ' ')] B=[$(@(B) -join ' ')] $($PSVersionTable.PSVersion)"
