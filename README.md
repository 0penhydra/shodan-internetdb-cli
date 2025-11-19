# Shodan InternetDB CLI

A command-line interface tool for querying Shodan's InternetDB API to retrieve information about IP addresses, including open ports, hostnames, domains, and Common Vulnerabilities and Exposures (CVEs).

## Description

This tool provides a straightforward way to query IP addresses against Shodan's InternetDB service. It can process single IP addresses or batch process multiple IPs from a file. The tool retrieves comprehensive information including hostnames, domains, open ports, and associated vulnerabilities for each queried IP address.

The results can be displayed in the terminal with color-coded output or exported to either JSON or plain text format for further analysis or record-keeping.

## Features

- Query single IP addresses or batch process from input files
- Retrieve hostnames, domains, and open ports
- Identify associated CVEs and vulnerabilities
- Export results in JSON or plain text format
- Color-coded terminal output for better readability
- Automatic dependency checking

## Requirements

- bash (Bourne Again Shell)
- curl (command-line tool for transferring data)
- jq (command-line JSON processor)

### Installing Dependencies

**Debian/Ubuntu:**
```bash
sudo apt-get install curl jq
```

**RHEL/CentOS/Fedora:**
```bash
sudo yum install curl jq
```

**macOS:**
```bash
brew install curl jq
```

## Installation

Clone the repository and navigate to the project directory:

```bash
git clone https://github.com/0penhydra/shodan-internetdb-cli.git
cd shodan-internetdb-cli
```

Make the script executable:

```bash
chmod +x shodan.sh
```

## Usage

### Basic Usage

Query a single IP address:
```bash
./shodan.sh 8.8.8.8
```

Query multiple IP addresses from a file:
```bash
./shodan.sh iplist.txt
```

### Output Options

Export results to JSON format:
```bash
./shodan.sh iplist.txt -o results.json
```

Export results to plain text format:
```bash
./shodan.sh 8.8.8.8 -o results.txt
```

### Input File Format

When using a file as input, format it with one IP address per line:
```
192.168.1.1
8.8.8.8
1.1.1.1
```

## File Structure

```
shodan-internetdb-cli/
├── shodan.sh          # Main script file
└── README.md          # Project documentation
```

## Output Formats

### Terminal Output

The tool displays color-coded information in the terminal:
- IP addresses in cyan
- Hostnames in blue
- Domains in yellow
- Open ports in green
- CVE entries in red

### JSON Output

Structured JSON format containing:
- IP address
- Array of hostnames
- Array of domains
- Array of open ports
- Array of CVE identifiers

### Text Output

Plain text format with organized sections for each IP address, including timestamp and formatted CVE listings.

## API Information

This tool utilizes Shodan's InternetDB API, which is a free service that provides:
- Open port information
- Known hostnames and domains
- Associated CVE records

API Endpoint: `https://internetdb.shodan.io/`

## Error Handling

The script includes error handling for:
- Missing dependencies
- Invalid IP addresses
- Network connectivity issues
- API request failures
- Invalid file paths

## Limitations

- Depends on Shodan InternetDB API availability
- Limited to information available in the InternetDB database
- Network connectivity required for API queries
- Rate limiting may apply based on API usage

## License

This project is provided as-is for educational and research purposes.

## Contributing

Contributions, issues, and feature requests are welcome. Please check the issues page on the GitHub repository before submitting new issues.

## Author

0penhydra

## Repository

https://github.com/0penhydra/shodan-internetdb-cli