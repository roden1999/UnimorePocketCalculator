window.currencyChart = null;

window.updateCurrencyChart = (labels, data, from, to) => {
    const ctx = document.getElementById('currencyChart').getContext('2d');

    if (window.currencyChart) {
        window.currencyChart.data.labels = labels;
        window.currencyChart.data.datasets[0].data = data;
        window.currencyChart.data.datasets[0].label = `${from} → ${to}`;
        window.currencyChart.update();
    } else {
        window.currencyChart = new Chart(ctx, {
            type: 'line',
            data: {
                labels: labels,
                datasets: [{
                    label: `${from} → ${to}`,
                    data: data,
                    borderColor: 'rgb(59,130,246)',
                    backgroundColor: 'rgba(59,130,246,0.2)',
                    fill: true,
                    tension: 0.3
                }]
            },
            options: {
                responsive: true,
                plugins: {
                    legend: { display: true },
                    tooltip: { mode: 'index', intersect: false }
                },
                scales: {
                    y: { beginAtZero: false }
                }
            }
        });
    }
}