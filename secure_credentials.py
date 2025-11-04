"""
Secure Credential Management for Robot Framework Web Login RPA
Uses Windows Credential Manager to store/retrieve credentials securely

Installation: pip install keyring

Usage:
    1. Store credentials: python secure_credentials.py --store
    2. Test retrieval: python secure_credentials.py --test
    3. Use with Robot: robot --variablefile secure_credentials.py WebLogin.robot
"""

import sys
import argparse
import getpass

try:
    import keyring
    KEYRING_AVAILABLE = True
except ImportError:
    KEYRING_AVAILABLE = False
    print("Warning: keyring module not installed. Install with: pip install keyring")


class SecureCredentials:
    """Manages secure credential storage using Windows Credential Manager"""
    
    SERVICE_NAME = 'RobotFramework_WebLogin'
    
    @classmethod
    def store_credentials(cls, url, username, password):
        """Store credentials securely in Windows Credential Manager"""
        if not KEYRING_AVAILABLE:
            raise ImportError("keyring module required. Install with: pip install keyring")
        
        # Store URL
        keyring.set_password(cls.SERVICE_NAME, 'url', url)
        
        # Store username
        keyring.set_password(cls.SERVICE_NAME, 'username', username)
        
        # Store password
        keyring.set_password(cls.SERVICE_NAME, username, password)
        
        print(f"✓ Credentials stored securely for {username}")
    
    @classmethod
    def get_url(cls):
        """Retrieve stored URL"""
        if not KEYRING_AVAILABLE:
            return 'https://example.com/login'
        return keyring.get_password(cls.SERVICE_NAME, 'url') or 'https://example.com/login'
    
    @classmethod
    def get_username(cls):
        """Retrieve stored username"""
        if not KEYRING_AVAILABLE:
            return 'your_username'
        return keyring.get_password(cls.SERVICE_NAME, 'username') or 'your_username'
    
    @classmethod
    def get_password(cls):
        """Retrieve stored password"""
        if not KEYRING_AVAILABLE:
            return 'your_password'
        
        username = cls.get_username()
        if username == 'your_username':
            return 'your_password'
        
        return keyring.get_password(cls.SERVICE_NAME, username) or 'your_password'
    
    @classmethod
    def delete_credentials(cls):
        """Delete stored credentials"""
        if not KEYRING_AVAILABLE:
            print("keyring module not available")
            return
        
        try:
            username = cls.get_username()
            keyring.delete_password(cls.SERVICE_NAME, 'url')
            keyring.delete_password(cls.SERVICE_NAME, 'username')
            if username != 'your_username':
                keyring.delete_password(cls.SERVICE_NAME, username)
            print("✓ Credentials deleted")
        except Exception as e:
            print(f"✗ Error deleting credentials: {e}")


def get_variables():
    """
    Robot Framework variable file interface
    Usage: robot --variablefile secure_credentials.py WebLogin.robot
    """
    return {
        'URL': SecureCredentials.get_url(),
        'USERNAME': SecureCredentials.get_username(),
        'PASSWORD': SecureCredentials.get_password(),
        'USERNAME_FIELD': 'id=edit-name',
        'PASSWORD_FIELD': 'id=edit-pass',
    }


def store_interactive():
    """Interactive credential storage"""
    print("\n" + "="*50)
    print("  Secure Credential Storage")
    print("="*50 + "\n")
    
    print("This will store your credentials securely in Windows Credential Manager\n")
    
    url = input("Enter login URL: ").strip()
    if not url:
        print("✗ URL cannot be empty")
        return
    
    username = input("Enter username: ").strip()
    if not username:
        print("✗ Username cannot be empty")
        return
    
    password = getpass.getpass("Enter password: ")
    if not password:
        print("✗ Password cannot be empty")
        return
    
    confirm_password = getpass.getpass("Confirm password: ")
    if password != confirm_password:
        print("✗ Passwords do not match")
        return
    
    SecureCredentials.store_credentials(url, username, password)
    print("\nCredentials stored successfully!")
    print("You can now run: robot --variablefile secure_credentials.py WebLogin.robot")


def test_retrieval():
    """Test credential retrieval"""
    print("\n" + "="*50)
    print("  Testing Credential Retrieval")
    print("="*50 + "\n")
    
    url = SecureCredentials.get_url()
    username = SecureCredentials.get_username()
    password = SecureCredentials.get_password()
    
    print(f"URL: {url}")
    print(f"Username: {username}")
    print(f"Password: {'*' * len(password)}")
    
    if url == 'https://example.com/login' or username == 'your_username':
        print("\n⚠ No credentials stored yet!")
        print("Run: python secure_credentials.py --store")
    else:
        print("\n✓ Credentials retrieved successfully!")


def main():
    """Main entry point"""
    parser = argparse.ArgumentParser(
        description='Secure credential management for Robot Framework'
    )
    parser.add_argument(
        '--store',
        action='store_true',
        help='Store credentials interactively'
    )
    parser.add_argument(
        '--test',
        action='store_true',
        help='Test credential retrieval'
    )
    parser.add_argument(
        '--delete',
        action='store_true',
        help='Delete stored credentials'
    )
    
    args = parser.parse_args()
    
    if not KEYRING_AVAILABLE:
        print("\n✗ ERROR: keyring module not installed")
        print("\nInstall it with:")
        print("  pip install keyring")
        print("\nOr install all requirements:")
        print("  pip install -r requirements_web.txt")
        sys.exit(1)
    
    if args.store:
        store_interactive()
    elif args.test:
        test_retrieval()
    elif args.delete:
        SecureCredentials.delete_credentials()
    else:
        # Show current configuration
        print("\nSecure Credentials Manager")
        print("="*50)
        print("\nAvailable commands:")
        print("  --store   Store credentials securely")
        print("  --test    Test credential retrieval")
        print("  --delete  Delete stored credentials")
        print("\nUsage with Robot Framework:")
        print("  robot --variablefile secure_credentials.py WebLogin.robot")
        print("\nCurrent stored credentials:")
        test_retrieval()


if __name__ == '__main__':
    main()

