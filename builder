<!DOCTYPE html>
<html lang="en">
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>QuantumOptions | Professional Strategy Builder</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/html2canvas/1.4.1/html2canvas.min.js"></script>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@400;700&family=Inter:wght@300;400;600&display=swap');
        body { background-color: #0f172a; color: #f1f5f9; font-family: 'Inter', sans-serif; }
        .glass-card { background: rgba(30, 41, 59, 0.7); backdrop-filter: blur(10px); border: 1px solid rgba(255,255,255,0.1); }
        input, select { background: #1e293b !important; border: 1px solid #334155 !important; color: white !important; font-family: 'JetBrains Mono', monospace; }
        .numeric { font-family: 'JetBrains Mono', monospace; }
    </style>
</head>
<body class="p-4 md:p-8">

    <div id="capture-area" class="max-w-7xl mx-auto">
        <header class="glass-card rounded-2xl p-6 mb-6 shadow-xl">
            <div class="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-6 gap-6">
                <div>
                    <label class="text-[10px] font-bold text-slate-500 uppercase tracking-widest">Stock / Index</label>
                    <input type="text" id="stockName" value="Britannia" class="w-full rounded mt-1 p-2 text-sm">
                </div>
                <div>
                    <label class="text-[10px] font-bold text-slate-500 uppercase tracking-widest">Spot Price (₹)</label>
                    <input type="number" id="spotPrice" value="6000" class="w-full rounded mt-1 p-2 text-sm" oninput="calculateAll()">
                </div>
                <div>
                    <label class="text-[10px] font-bold text-slate-500 uppercase tracking-widest">Account Size (₹)</label>
                    <input type="number" id="accSize" value="500000" class="w-full rounded mt-1 p-2 text-sm">
                </div>
                <div>
                    <label class="text-[10px] font-bold text-slate-500 uppercase tracking-widest">Lot Size</label>
                    <input type="number" id="lotSize" value="125" class="w-full rounded mt-1 p-2 text-sm" oninput="calculateAll()">
                </div>
                <div>
                    <label class="text-[10px] font-bold text-slate-500 uppercase tracking-widest">Expiry Days</label>
                    <input type="number" id="expiryDays" value="7" class="w-full rounded mt-1 p-2 text-sm" oninput="calculateAll()">
                </div>
                <div class="flex items-end">
                    <button onclick="addStrike()" class="bg-blue-600 hover:bg-blue-500 text-white font-bold py-2 px-4 rounded-lg w-full transition shadow-lg shadow-blue-900/20">Add Leg</button>
                </div>
            </div>
        </header>

        <div class="grid grid-cols-1 lg:grid-cols-12 gap-6">
            <div class="lg:col-span-8 space-y-6">
                <section class="glass-card rounded-2xl p-6 overflow-hidden">
                    <div class="flex justify-between items-center mb-6">
                        <h2 class="text-xl font-bold tracking-tight">Strategy Builder</h2>
                        <div class="flex gap-2">
                            <button onclick="neutralizeDelta()" class="bg-emerald-600 hover:bg-emerald-500 text-[10px] px-3 py-1.5 rounded font-bold uppercase tracking-tighter">Delta Neutralizer</button>
                            <button onclick="downloadPDF()" class="bg-slate-700 hover:bg-slate-600 text-[10px] px-3 py-1.5 rounded font-bold uppercase tracking-tighter">Download PDF</button>
                        </div>
                    </div>
                    <div class="overflow-x-auto">
                        <table class="w-full text-left text-sm">
                            <thead>
                                <tr class="text-slate-500 border-b border-slate-800">
                                    <th class="pb-3">Strike</th>
                                    <th class="pb-3">Type</th>
                                    <th class="pb-3">Bid (₹)</th>
                                    <th class="pb-3">Ask (₹)</th>
                                    <th class="pb-3">Lots</th>
                                    <th class="pb-3">IV %</th>
                                    <th class="pb-3">Action</th>
                                </tr>
                            </thead>
                            <tbody id="strikeRows" class="divide-y divide-slate-800"></tbody>
                        </table>
                    </div>
                </section>

                <section class="glass-card rounded-2xl p-6">
                    <h2 class="text-xl font-bold mb-4 text-blue-400">P&L Payoff Chart</h2>
                    <canvas id="payoffChart" height="140"></canvas>
                </section>
            </div>

            <div class="lg:col-span-4 space-y-6">
                <section class="glass-card rounded-2xl p-6">
                    <h2 class="text-[10px] font-bold text-slate-500 uppercase mb-4 tracking-widest">Net Portfolio Greeks</h2>
                    <div id="netGreeksDisplay" class="grid grid-cols-2 gap-4"></div>
                </section>

                <section class="glass-card rounded-2xl p-6 border-l-4 border-amber-500 bg-amber-500/5">
                    <h2 class="text-[10px] font-bold text-amber-500 uppercase mb-4 tracking-widest">Risk & P&L Analysis</h2>
                    <div id="riskDisplay" class="space-y-3 text-sm"></div>
                </section>

                <section class="glass-card rounded-2xl p-6 bg-blue-900/10">
                    <h2 class="text-[10px] font-bold text-blue-400 uppercase mb-2 tracking-widest">Quant Recommendations</h2>
                    <p id="recommendationText" class="text-xs italic text-slate-400 leading-relaxed"></p>
                </section>
            </div>
        </div>

        <section class="glass-card rounded-2xl p-6 mt-6 overflow-hidden">
            <h2 class="text-xl font-bold mb-6">Individual Leg Analysis</h2>
            <div class="overflow-x-auto">
                <table class="w-full text-left text-sm">
                    <thead class="text-slate-500 border-b border-slate-800">
                        <tr>
                            <th class="pb-3">Leg</th>
                            <th class="pb-3">Moneyness</th>
                            <th class="pb-3">IV</th>
                            <th class="pb-3">Delta</th>
                            <th class="pb-3">Gamma</th>
                            <th class="pb-3">Theta</th>
                            <th class="pb-3">Vega</th>
                            <th class="pb-3">Value</th>
                        </tr>
                    </thead>
                    <tbody id="detailedTable" class="divide-y divide-slate-800 numeric"></tbody>
                </table>
            </div>
        </section>
    </div>

    <script>
        // --- Quantitative Engine (Black-Scholes Audited) ---
        const BS = {
            n(x) { return Math.exp(-0.5 * x * x) / Math.sqrt(2 * Math.PI); },
            N(x) {
                const a1 = 0.31938153, a2 = -0.356563782, a3 = 1.781477937, a4 = -1.821255978, a5 = 1.330274429;
                const L = Math.abs(x), K = 1.0 / (1.0 + 0.2316419 * L);
                let w = 1.0 - 1.0 / Math.sqrt(2 * Math.PI) * Math.exp(-L * L / 2) * (a1 * K + a2 * K * K + a3 * Math.pow(K, 3) + a4 * Math.pow(K, 4) + a5 * Math.pow(K, 5));
                return x < 0 ? 1.0 - w : w;
            },
            calculate(S, K, T, r, v, type) {
                T = Math.max(T / 365, 0.000001); 
                v = v / 100; r = r / 100;
                const d1 = (Math.log(S / K) + (r + v * v / 2) * T) / (v * Math.sqrt(T));
                const d2 = d1 - v * Math.sqrt(T);
                
                const gamma = this.n(d1) / (S * v * Math.sqrt(T));
                const vega = S * Math.sqrt(T) * this.n(d1) / 100;

                let delta, theta;
                if (type === 'CE') {
                    delta = this.N(d1);
                    theta = (-S * v * this.n(d1) / (2 * Math.sqrt(T)) - r * K * Math.exp(-r * T) * this.N(d2)) / 365;
                } else {
                    delta = this.N(d1) - 1;
                    theta = (-S * v * this.n(d1) / (2 * Math.sqrt(T)) + r * K * Math.exp(-r * T) * this.N(-d2)) / 365;
                }
                return { delta, gamma, theta, vega };
            }
        };

        let legs = [];
        let payoffChart = null;

        function addStrike() {
            const spot = parseFloat(document.getElementById('spotPrice').value);
            legs.push({ id: Date.now(), strike: spot, type: 'CE', bid: 120, ask: 122, lots: 1, iv: 15 });
            renderBuilder();
            calculateAll();
        }

        function removeLeg(id) {
            legs = legs.filter(l => l.id !== id);
            renderBuilder();
            calculateAll();
        }

        function updateLeg(id, field, value) {
            const leg = legs.find(l => l.id === id);
            leg[field] = (field === 'type') ? value : parseFloat(value);
            calculateAll();
        }

        function renderBuilder() {
            const container = document.getElementById('strikeRows');
            container.innerHTML = legs.map(leg => `
                <tr class="hover:bg-slate-800/30 transition">
                    <td class="py-3"><input type="number" value="${leg.strike}" class="w-20 p-1.5 rounded" onchange="updateLeg(${leg.id}, 'strike', this.value)"></td>
                    <td><select class="p-1.5 rounded text-xs" onchange="updateLeg(${leg.id}, 'type', this.value)"><option value="CE" ${leg.type==='CE'?'selected':''}>Call</option><option value="PE" ${leg.type==='PE'?'selected':''}>Put</option></select></td>
                    <td><input type="number" value="${leg.bid}" class="w-20 p-1.5 rounded" onchange="updateLeg(${leg.id}, 'bid', this.value)"></td>
                    <td><input type="number" value="${leg.ask}" class="w-20 p-1.5 rounded" onchange="updateLeg(${leg.id}, 'ask', this.value)"></td>
                    <td><input type="number" value="${leg.lots}" class="w-16 p-1.5 rounded" onchange="updateLeg(${leg.id}, 'lots', this.value)"></td>
                    <td><input type="number" value="${leg.iv}" class="w-16 p-1.5 rounded" onchange="updateLeg(${leg.id}, 'iv', this.value)"></td>
                    <td><button onclick="removeLeg(${leg.id})" class="text-red-500 hover:bg-red-500/10 p-2 rounded transition">✕</button></td>
                </tr>
            `).join('');
        }

        function calculateAll() {
            const spot = parseFloat(document.getElementById('spotPrice').value);
            const dte = parseFloat(document.getElementById('expiryDays').value);
            const lotSize = parseFloat(document.getElementById('lotSize').value);
            
            let netGreeks = { delta: 0, gamma: 0, theta: 0, vega: 0, spreadValue: 0 };
            const detailedBody = document.getElementById('detailedTable');
            detailedBody.innerHTML = '';

            legs.forEach(leg => {
                const g = BS.calculate(spot, leg.strike, dte, 7, leg.iv, leg.type);
                const qty = leg.lots * lotSize;
                
                // AUDITED MONEYNESS LOGIC
                let moneyness = "";
                const diff = Math.abs(spot - leg.strike);
                if (diff < (spot * 0.002)) moneyness = "ATM"; // 0.2% tolerance for ATM
                else if (leg.type === 'CE') moneyness = spot > leg.strike ? "ITM" : "OTM";
                else moneyness = spot < leg.strike ? "ITM" : "OTM";

                const avgPrice = (leg.bid + leg.ask) / 2;
                netGreeks.delta += g.delta * qty;
                netGreeks.gamma += g.gamma * qty;
                netGreeks.theta += g.theta * qty;
                netGreeks.vega += g.vega * qty;
                netGreeks.spreadValue += avgPrice * qty;

                detailedBody.innerHTML += `
                    <tr class="hover:bg-slate-800/30">
                        <td class="py-3">${leg.type} ${leg.strike}</td>
                        <td class="${moneyness === 'ITM' ? 'text-emerald-400' : (moneyness === 'ATM' ? 'text-blue-400' : 'text-amber-400')} font-bold">${moneyness}</td>
                        <td>${leg.iv}%</td>
                        <td>${(g.delta * qty).toFixed(2)}</td>
                        <td>${(g.gamma * qty).toFixed(4)}</td>
                        <td>${(g.theta * qty).toFixed(2)}</td>
                        <td>${(g.vega * qty).toFixed(2)}</td>
                        <td class="text-blue-300">₹${(avgPrice * qty).toLocaleString()}</td>
                    </tr>
                `;
            });

            updateNetGreeksUI(netGreeks);
            updateRiskUI(netGreeks);
            updateChart(spot, dte, lotSize);
        }

        function updateNetGreeksUI(g) {
            const metrics = [
                { n: 'Delta', v: g.delta.toFixed(2), c: g.delta > 0 ? 'text-emerald-400' : 'text-red-400' },
                { n: 'Gamma', v: g.gamma.toFixed(4), c: 'text-purple-400' },
                { n: 'Theta', v: g.theta.toFixed(2), c: 'text-red-400' },
                { n: 'Vega', v: g.vega.toFixed(2), c: 'text-orange-400' }
            ];
            document.getElementById('netGreeksDisplay').innerHTML = metrics.map(m => `
                <div class="p-4 rounded-xl bg-slate-800/50 border border-slate-700/50">
                    <p class="text-[9px] text-slate-500 uppercase tracking-tighter mb-1">${m.n}</p>
                    <p class="text-xl font-bold ${m.c} numeric">${m.v}</p>
                </div>
            `).join('');
        }

        function updateRiskUI(g) {
            const riskCont = document.getElementById('riskDisplay');
            riskCont.innerHTML = `
                <div class="flex justify-between items-center">
                    <span class="text-slate-400">Net Debit (Outflow):</span>
                    <span class="font-bold text-lg text-blue-400">₹${g.spreadValue.toLocaleString()}</span>
                </div>
                <div class="flex justify-between items-center">
                    <span class="text-slate-400">Stop Loss (20%):</span>
                    <span class="text-red-400 font-semibold">₹${(g.spreadValue * 0.2).toLocaleString()}</span>
                </div>
                <div class="flex justify-between items-center">
                    <span class="text-slate-400">Time Decay/Day:</span>
                    <span class="text-red-300">₹${Math.abs(g.theta).toFixed(2)}</span>
                </div>
            `;
            
            document.getElementById('recommendationText').innerText = g.delta > 50 
                ? "Directional Bias: Aggressively Bullish. Consider adding OTM Put protection or trimming Long Calls to reduce Vega risk." 
                : "Exposure is balanced. Monitor Theta decay as expiry approaches.";
        }

        function updateChart(spot, dte, lotSize) {
            const ctx = document.getElementById('payoffChart').getContext('2d');
            const labels = [], data = [];
            
            // Calculate range: 5% around spot
            for (let i = 0.95; i <= 1.05; i += 0.005) {
                const testSpot = spot * i;
                labels.push(testSpot.toFixed(0));
                let pl = 0;
                legs.forEach(leg => {
                    const avgPrice = (leg.bid + leg.ask) / 2;
                    let payout = leg.type === 'CE' ? Math.max(0, testSpot - leg.strike) : Math.max(0, leg.strike - testSpot);
                    pl += (payout - avgPrice) * leg.lots * lotSize;
                });
                data.push(pl);
            }

            if (payoffChart) payoffChart.destroy();
            payoffChart = new Chart(ctx, {
                type: 'line',
                data: {
                    labels,
                    datasets: [{
                        label: 'P&L at Expiry',
                        data,
                        borderColor: '#3b82f6',
                        borderWidth: 3,
                        backgroundColor: 'rgba(59, 130, 246, 0.1)',
                        fill: true,
                        tension: 0.3,
                        pointRadius: 2
                    }]
                },
                options: {
                    responsive: true,
                    scales: {
                        y: { grid: { color: '#1e293b' }, ticks: { color: '#64748b' } },
                        x: { grid: { display: false }, ticks: { color: '#64748b' } }
                    },
                    plugins: { legend: { display: false } }
                }
            });
        }

        function neutralizeDelta() {
            const netDelta = parseFloat(document.querySelectorAll('#netGreeksDisplay p.text-xl')[0].innerText);
            if (Math.abs(netDelta) < 5) return alert("Delta is already neutral.");
            const action = netDelta > 0 ? "Sell" : "Buy";
            alert(`Adjustment: To neutralize ${netDelta.toFixed(2)} Delta, ${action} approximately ${Math.abs(Math.round(netDelta/50))} ATM Lots.`);
        }

        async function downloadPDF() {
            const { jsPDF } = window.jspdf;
            const doc = new jsPDF('p', 'mm', 'a4');
            const canvas = await html2canvas(document.getElementById('capture-area'), { backgroundColor: '#0f172a' });
            const imgData = canvas.toDataURL('image/png');
            doc.addImage(imgData, 'PNG', 5, 5, 200, 160);
            doc.save("QuantumOptions_Report.pdf");
        }

        // Init with one leg
        addStrike();
    </script>
</body>
</html>
