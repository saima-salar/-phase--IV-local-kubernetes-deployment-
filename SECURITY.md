# Security Policy

## Supported Versions

We release patches for security vulnerabilities. The latest version receives security updates.

## Reporting a Vulnerability

Please report security vulnerabilities by opening an issue in this repository or contacting the maintainers directly.

## Security Best Practices

### Environment Variables
- Never commit `.env` files to version control
- Use strong, randomly generated secrets:
  ```bash
  # Generate a secure JWT secret
  openssl rand -hex 32
  ```
- Always use `.env.example` as a template for required environment variables
- Store sensitive information in environment variables, not in source code

### Secrets Management
- The application should not contain hardcoded secrets
- Use environment variables for all sensitive configuration
- Remove any fallback secrets in production deployments
- Rotate secrets regularly

### Authentication & Authorization
- Use strong password hashing (bcrypt)
- Implement proper JWT token validation
- Follow the principle of least privilege
- Regularly audit access controls

## Secure Deployment
- Ensure all secrets are passed via environment variables
- Use encrypted storage for sensitive data
- Implement proper logging without exposing sensitive information
- Regular security audits of dependencies