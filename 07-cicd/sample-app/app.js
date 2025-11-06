const express = require('express');
const app = express();
const port = process.env.PORT || 3000;

// Health check endpoint
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    version: process.env.APP_VERSION || '1.0.0'
  });
});

// Ready check endpoint
app.get('/ready', (req, res) => {
  res.status(200).json({
    status: 'ready',
    timestamp: new Date().toISOString()
  });
});

// Main application endpoint
app.get('/', (req, res) => {
  const version = process.env.APP_VERSION || '1.0.0';
  const color = process.env.APP_COLOR || 'blue';
  
  res.send(`
    <html>
      <head>
        <title>Sample App ${version}</title>
        <style>
          body { 
            font-family: Arial, sans-serif; 
            background-color: ${color === 'blue' ? '#e3f2fd' : '#f3e5f5'}; 
            text-align: center; 
            padding: 50px;
          }
          .container { 
            max-width: 600px; 
            margin: 0 auto; 
            background: white; 
            padding: 30px; 
            border-radius: 10px; 
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
          }
          .version { 
            color: ${color === 'blue' ? '#1976d2' : '#7b1fa2'}; 
            font-size: 24px; 
            font-weight: bold;
          }
        </style>
      </head>
      <body>
        <div class="container">
          <h1>Welcome to Sample App</h1>
          <p class="version">Version: ${version}</p>
          <p>Environment: ${color}</p>
          <p>Hostname: ${require('os').hostname()}</p>
          <p>Timestamp: ${new Date().toISOString()}</p>
          <hr>
          <h3>Available Endpoints:</h3>
          <ul style="text-align: left;">
            <li><a href="/">/ - Main page</a></li>
            <li><a href="/health">/health - Health check</a></li>
            <li><a href="/ready">/ready - Ready check</a></li>
            <li><a href="/api/users">/api/users - Sample API</a></li>
          </ul>
        </div>
      </body>
    </html>
  `);
});

// Sample API endpoint
app.get('/api/users', (req, res) => {
  res.json({
    users: [
      { id: 1, name: 'John Doe', email: 'john@example.com' },
      { id: 2, name: 'Jane Smith', email: 'jane@example.com' }
    ],
    version: process.env.APP_VERSION || '1.0.0',
    hostname: require('os').hostname()
  });
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('SIGTERM received, shutting down gracefully');
  process.exit(0);
});

app.listen(port, () => {
  console.log(`Sample app listening on port ${port}`);
  console.log(`Version: ${process.env.APP_VERSION || '1.0.0'}`);
  console.log(`Environment: ${process.env.APP_COLOR || 'blue'}`);
});