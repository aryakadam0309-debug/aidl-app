# Systematic fix for all simulation files with Scaffold wrapper
# This applies the exact transformation that worked for dl1_sim.dart

$filesToFix = @(
    "lib/sims/handdrawn_digits_sim.dart",
    "lib/sims/ai/ai1_search_sim.dart",
    "lib/sims/ai/ai2_csp_sim.dart",
    "lib/sims/ai/ai3_fuzzy_sim.dart",
    "lib/sims/ai/ai4_genetic_sim.dart",
    "lib/sims/ai/ai5_qlearning_sim.dart",
    "lib/sims/ai/ai6_ocr_sim.dart",
    "lib/sims/ai/ai7_pose_sim.dart",
    "lib/sims/dl/dl2_sim.dart",
    "lib/sims/dl/dl3_sim.dart",
    "lib/sims/dl/dl4_sim.dart",
    "lib/sims/dl/dl5_sim.dart",
    "lib/sims/dl/dl6_sim.dart",
    "lib/sims/dl/dl7_sim.dart",
    "lib/sims/dl/dl8_sim.dart",
    "lib/sims/dl/dl9_sim.dart",
    "lib/sims/ml/ml1_sim.dart",
    "lib/sims/ml/ml2_sim.dart",
    "lib/sims/ml/ml3_sim.dart",
    "lib/sims/ml/ml4_sim.dart",
    "lib/sims/ml/ml5_sim.dart",
    "lib/sims/ml/ml6_sim.dart",
    "lib/sims/ml/ml7_sim.dart",
    "lib/sims/ml/ml8_sim.dart",
    "lib/sims/ml/ml9_sim.dart",
    "lib/sims/ml/ml10_sim.dart",
    "lib/sims/ml/ml11_sim.dart",
    "lib/sims/sc/sc1_sim.dart",
    "lib/sims/sc/sc2_sim.dart",
    "lib/sims/sc/sc3_sim.dart",
    "lib/sims/sc/sc4_sim.dart",
    "lib/sims/sc/sc5_sim.dart",
    "lib/sims/sc/sc6_sim.dart",
    "lib/sims/st/st1_sim.dart",
    "lib/sims/st/st2_sim.dart",
    "lib/sims/st/st3_sim.dart",
    "lib/sims/st/st4_sim.dart",
    "lib/sims/st/st5_sim.dart",
    "lib/sims/st/st6_sim.dart",
    "lib/sims/st/st7_sim.dart",
    "lib/sims/st/st8_sim.dart"
)

$fixedCount = 0
$errorCount = 0

foreach ($file in $filesToFix) {
    $fullPath = Join-Path "C:\Users\Arya\Downloads\AIDL-VLab\aidl_vlab" $file
    
    if (-not (Test-Path $fullPath)) {
        Write-Host "✗ Not found: $file" -ForegroundColor Yellow
        $errorCount++
        continue
    }
    
    try {
        $content = Get-Content $fullPath -Raw
        $original = $content
        
        # Pattern 1: Remove Scaffold wrapper (Scaffold(appBar:...,body:SafeArea(child:SingleChildScrollView(padding:...,child:Column(
        # Replace with just Column(
        $content = $content -replace '(?s)return Scaffold\s*\(\s*appBar:\s*AppBar\([^)]*\)\s*,\s*body:\s*SafeArea\s*\(\s*child:\s*SingleChildScrollView\s*\(\s*padding:\s*const EdgeInsets\.all\(\d+\)\s*,\s*child:\s*Column\s*\(', 'return Column('
        
        # Pattern 2: If pattern 1 didn't match, try without appBar
        if ($content -eq $original) {
            $content = $content -replace '(?s)return Scaffold\s*\(\s*body:\s*SafeArea\s*\(\s*child:\s*SingleChildScrollView\s*\(\s*padding:\s*const EdgeInsets\.all\(\d+\)\s*,\s*child:\s*Column\s*\(', 'return Column('
        }
        
        # Pattern 3: Try ListView pattern
        if ($content -eq $original) {
            $content = $content -replace '(?s)return Scaffold\s*\(\s*body:\s*ListView\s*\(\s*padding:\s*const EdgeInsets\.all\(\d+\)\s*,\s*children:\s*\[', 'return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: ['
        }
        
        if ($content -ne $original) {
            # Remove extra closing brackets at end of build method
            # Look for pattern: ],),),),); or ],),),); or ],),); 
            # Replace with ]);
            $content = $content -replace '(?s)(\]|\)),\s*\),\s*\),\s*\),\s*\);(\s*}\s*}\s*class)', '$1);$2'
            $content = $content -replace '(?s)(\]|\)),\s*\),\s*\),\s*\);(\s*}\s*}\s*class)', '$1);$2'
            $content = $content -replace '(?s)(\]|\)),\s*\),\s*\);(\s*}\s*}\s*class)', '$1);$2'
            
            Set-Content -Path $fullPath -Value $content -NoNewline
            Write-Host "✓ Fixed: $file" -ForegroundColor Green
            $fixedCount++
        } else {
            Write-Host "- Skipped (no match): $file" -ForegroundColor Gray
        }
    }
    catch {
        Write-Host "✗ Error processing $file : $_" -ForegroundColor Red
        $errorCount++
    }
}

Write-Host "`nSummary: $fixedCount fixed, $errorCount errors"
