using Kayon.Api.Controllers;
using Kayon.Api.DTOs;
using Kayon.Api.Services;
using Microsoft.AspNetCore.Mvc;
using Moq;
using Xunit;
using System.Threading.Tasks;
using Microsoft.Extensions.Options;
using Kayon.Api.Configurations;
using Microsoft.Extensions.Logging;
using Kayon.Api.Models;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Configuration;

namespace Kayon.Api.Tests
{
    public class AuthControllerTests
    {
        private readonly Mock<IUserService> _userServiceMock;
        private readonly Mock<IUserAgencyService> _userAgencyServiceMock;
        private readonly Mock<IOptions<JwtSettings>> _jwtSettingsMock;
        private readonly Mock<ILogger<AuthController>> _loggerMock;
        private readonly Mock<IAltchaService> _altchaServiceMock;
        private readonly IMemoryCache _cache;
        private readonly Mock<IConfiguration> _configurationMock;
        private readonly AuthController _controller;

        public AuthControllerTests()
        {
            _userServiceMock = new Mock<IUserService>();
            _userAgencyServiceMock = new Mock<IUserAgencyService>();
            _jwtSettingsMock = new Mock<IOptions<JwtSettings>>();
            _jwtSettingsMock.Setup(x => x.Value).Returns(new JwtSettings 
            { 
                SecretKey = "ThisIsAVerySecureSecretKeyForTestingPurposesOnly123456789",
                Issuer = "KayonAPI",
                Audience = "KayonMobile",
                ExpirationInMinutes = 60, 
                RefreshTokenExpirationInDays = 7 
            });
            _loggerMock = new Mock<ILogger<AuthController>>();
            _altchaServiceMock = new Mock<IAltchaService>();
            _cache = new MemoryCache(new MemoryCacheOptions());
            _configurationMock = new Mock<IConfiguration>();
            _controller = new AuthController(
                _userServiceMock.Object,
                _userAgencyServiceMock.Object,
                _jwtSettingsMock.Object,
                _loggerMock.Object,
                _altchaServiceMock.Object,
                _cache,
                _configurationMock.Object);
        }

        [Fact]
        public async Task Login_WithValidCredentials_ReturnsToken()
        {
            // Arrange
            var request = new LoginRequestDto { Email = "test@example.com", Password = "password", AltchaPayload = "ok" };
            var user = new User 
            { 
                Id = "123",
                Email = request.Email, 
                IsActive = true, 
                PasswordHash = "hash",
                FirstName = "Test",
                LastName = "User",
                Role = UserRole.Administrator
            };
            _userServiceMock.Setup(s => s.ValidateCredentialsAsync(request.Email, request.Password))
                .ReturnsAsync(user);
            _altchaServiceMock.Setup(s => s.ValidatePayloadAsync(request.AltchaPayload!))
                .ReturnsAsync(true);
            _userServiceMock.Setup(s => s.SetRefreshTokenAsync(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<System.DateTime>()))
                .ReturnsAsync(true);

            // Act
            var result = await _controller.Login(request);

            // Assert
            var actionResult = Assert.IsType<ActionResult<ApiResponseDto<LoginResponseDto>>>(result);
            var okResult = Assert.IsType<OkObjectResult>(actionResult.Result);
            Assert.Equal(200, okResult.StatusCode);
            var apiResponse = Assert.IsType<ApiResponseDto<LoginResponseDto>>(okResult.Value);
            Assert.True(apiResponse.Success);
            Assert.NotNull(apiResponse.Data);
            Assert.NotNull(apiResponse.Data.AccessToken);
            Assert.NotNull(apiResponse.Data.RefreshToken);
            Assert.Equal(user.Email, apiResponse.Data.User.Email);
        }

        [Fact]
        public async Task Login_WithInvalidCredentials_ReturnsBadRequest()
        {
            // Arrange
            var request = new LoginRequestDto { Email = "wrong@example.com", Password = "badpass", AltchaPayload = "ok" };
            _altchaServiceMock.Setup(s => s.ValidatePayloadAsync(request.AltchaPayload!))
                .ReturnsAsync(true);
            _userServiceMock.Setup(s => s.ValidateCredentialsAsync(request.Email, request.Password))
                .ReturnsAsync((User)null);

            // Act
            var result = await _controller.Login(request);

            // Assert
            var actionResult = Assert.IsType<ActionResult<ApiResponseDto<LoginResponseDto>>>(result);
            var badRequest = Assert.IsType<BadRequestObjectResult>(actionResult.Result);
            Assert.Equal(400, badRequest.StatusCode);
            var apiResponse = Assert.IsType<ApiResponseDto<LoginResponseDto>>(badRequest.Value);
            Assert.False(apiResponse.Success);
            Assert.Null(apiResponse.Data);
        }
    }
}
